import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oneflock/foundation/device_services.dart';
import 'package:oneflock/storage/local_repositories.dart';
import 'package:oneflock/storage/storage_bootstrap.dart';
import 'package:sqlite3/sqlite3.dart';

class MemoryKeyStore implements StorageKeyStore {
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;
}

class FixedClock implements Clock {
  @override
  DateTime now() => DateTime.utc(2026, 12, 28, 1);
}

class FixedIds implements IdSource {
  @override
  String next() => '00000000-0000-4000-8000-000000000001';
}

void main() {
  late Directory directory;
  late File file;
  late MemoryKeyStore keys;
  const marker = 'SYNTHETIC_AUDIT_MARKER_ONEFLOCK';

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('oneflock-test-');
    file = File('${directory.path}/local.sqlite');
    keys = MemoryKeyStore();
  });

  tearDown(() async => directory.delete(recursive: true));

  test('reopens a committed encrypted record with the same key', () async {
    final database = await openProtectedStorage(file, keys);
    await LocalAuditRepository(
      database,
      FixedClock(),
      FixedIds(),
    ).record(marker);
    await database.close();

    final bytes = await file.readAsBytes();
    expect(latin1.decode(bytes), isNot(contains(marker)));
    expect(
      latin1.decode(bytes.take(16).toList()),
      isNot(contains('SQLite format')),
    );
    final unkeyed = sqlite3.open(file.path);
    try {
      expect(
        () => unkeyed.select('SELECT * FROM audit_entries'),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      unkeyed.close();
    }
    final reopened = await openProtectedStorage(file, keys);
    try {
      final audit = await reopened.select(reopened.auditEntries).getSingle();
      expect(audit.action, marker);
      expect(audit.recordedAt.toUtc(), FixedClock().now());
    } finally {
      await reopened.close();
    }
  });

  test('missing or wrong keys preserve existing database bytes', () async {
    final database = await openProtectedStorage(file, keys);
    await LocalAuditRepository(
      database,
      FixedClock(),
      FixedIds(),
    ).record(marker);
    await database.close();
    final before = await file.readAsBytes();
    final replacement = MemoryKeyStore();
    await expectLater(
      openProtectedStorage(file, replacement),
      throwsStateError,
    );
    expect(replacement.key, isNull);
    replacement.key = List.filled(64, 'f').join();
    await expectLater(
      openProtectedStorage(file, replacement),
      throwsA(anything),
    );
    expect(await file.readAsBytes(), before);
  });

  test('a failed transaction rolls back both audit and outbox', () async {
    final database = await openProtectedStorage(file, keys);
    try {
      final audit = LocalAuditRepository(database, FixedClock(), FixedIds());
      final outbox = LocalOutboxRepository(database, FixedClock());
      await expectLater(
        database.transaction(() async {
          await audit.record(marker);
          await outbox.enqueue(
            churchId: 'synthetic-church',
            operationId: 'synthetic-operation',
            operationKind: 'test',
            payload: '{}',
          );
          throw StateError('Injected failure');
        }),
        throwsStateError,
      );
      expect(await database.select(database.auditEntries).get(), isEmpty);
      expect(await database.select(database.outboxEntries).get(), isEmpty);
    } finally {
      await database.close();
    }
  });

  test(
    'migrates an encrypted v1 fixture without losing audit history',
    () async {
      keys.key = List.filled(64, 'a').join();
      final legacy = sqlite3.open(file.path);
      legacy.execute("PRAGMA cipher = 'chacha20'");
      legacy.execute("PRAGMA key = '${keys.key}'");
      legacy.execute(
        'CREATE TABLE audit_entries (id TEXT NOT NULL PRIMARY KEY, action TEXT NOT NULL, recorded_at INTEGER NOT NULL)',
      );
      legacy.execute('INSERT INTO audit_entries VALUES (?, ?, ?)', [
        'seed-id',
        marker,
        1798419600,
      ]);
      legacy.execute('PRAGMA user_version = 1');
      legacy.close();

      final migrated = await openProtectedStorage(file, keys);
      try {
        expect(
          (await migrated.select(migrated.auditEntries).getSingle()).action,
          marker,
        );
        expect(await migrated.select(migrated.outboxEntries).get(), isEmpty);
      } finally {
        await migrated.close();
      }
    },
  );
  test('upgrades a Phase 03 database while preserving the encrypted audit and outbox', () async {
    keys.key = List.filled(64, 'b').join();
    final old = sqlite3.open(file.path);
    old.execute("PRAGMA cipher = 'chacha20'");
    old.execute("PRAGMA key = '${keys.key}'");
    old.execute(
      'CREATE TABLE audit_entries (id TEXT NOT NULL PRIMARY KEY, action TEXT NOT NULL, recorded_at INTEGER NOT NULL)',
    );
    old.execute(
      'CREATE TABLE outbox_entries (church_id TEXT NOT NULL, operation_id TEXT NOT NULL, operation_kind TEXT NOT NULL, payload TEXT NOT NULL, queued_at INTEGER NOT NULL, PRIMARY KEY (church_id, operation_id))',
    );
    old.execute('INSERT INTO audit_entries VALUES (?, ?, ?)', [
      'old-audit',
      marker,
      1798419600,
    ]);
    old.execute('INSERT INTO outbox_entries VALUES (?, ?, ?, ?, ?)', [
      'synthetic-church',
      'old-op',
      'test',
      '{}',
      1798419600,
    ]);
    old.execute('PRAGMA user_version = 2');
    old.close();
    final database = await openProtectedStorage(file, keys);
    try {
      expect(
        (await database.select(database.auditEntries).getSingle()).action,
        marker,
      );
      expect(
        (await database.select(database.outboxEntries).getSingle()).operationId,
        'old-op',
      );
      expect(await database.select(database.localInstallations).get(), isEmpty);
    } finally {
      await database.close();
    }
  });
  test('T20 · upgrades schema 4 with existing attendance', () async {
    final original = await openProtectedStorage(file, keys);
    await original.close();
    final old = sqlite3.open(file.path);
    old.execute("PRAGMA cipher = 'chacha20'");
    old.execute("PRAGMA key = '${keys.key}'");
    old.execute('DROP TABLE attendance_reversals');
    old.execute('DROP TABLE kiosk_assignments');
    old.execute(
      'ALTER TABLE worship_occurrences DROP COLUMN check_in_starts_at',
    );
    old.execute('ALTER TABLE worship_occurrences DROP COLUMN check_in_ends_at');
    old.execute('''
      INSERT INTO worship_occurrences
        (id, church_id, campus_id, name, zone, local_date, starts_at, ends_at)
      VALUES ('sample-service', 'sample-church', 'sample-campus',
        'Sample worship', 'Asia/Manila', '2026-12-28', 1798419600, 1798423200)
    ''');
    old.execute('''
      INSERT INTO people (id, church_id, campus_id, code, name, name_key,
        kind, registration_notice, registered_at)
      VALUES ('sample-person', 'sample-church', 'sample-campus', 'P-01',
        'Sample person', 'sample person', 'visitor', 'sample-notice', 1798419600)
    ''');
    old.execute('''
      INSERT INTO attendance_records (id, occurrence_id, person_id, method, recorded_at)
      VALUES ('sample-record', 'sample-service', 'sample-person', 'manual', 1798419600)
    ''');
    old.execute('PRAGMA user_version = 4');
    old.close();
    final upgraded = await openProtectedStorage(file, keys);
    try {
      expect(
        (await upgraded.select(upgraded.attendanceRecords).getSingle()).id,
        'sample-record',
      );
      expect(
        await upgraded.select(upgraded.attendanceReversals).get(),
        isEmpty,
      );
    } finally {
      await upgraded.close();
    }
  });
}
