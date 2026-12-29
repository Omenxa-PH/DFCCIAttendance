import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'local_database.g.dart';

class AuditEntries extends Table {
  TextColumn get id => text()();
  TextColumn get action => text()();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get churchId => text().nullable()();
  TextColumn get actorId => text().nullable()();
  TextColumn get subjectId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class OutboxEntries extends Table {
  TextColumn get churchId => text()();
  TextColumn get operationId => text()();
  TextColumn get operationKind => text()();
  TextColumn get payload => text()();
  DateTimeColumn get queuedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {churchId, operationId};
}

class LocalInstallations extends Table {
  IntColumn get slot =>
      integer().customConstraint('NOT NULL CHECK (slot = 1)')();
  TextColumn get churchId => text()();
  TextColumn get churchName => text()();
  TextColumn get campusId => text()();
  TextColumn get campusName => text()();
  TextColumn get deviceId => text()();
  TextColumn get timeZone => text()();
  TextColumn get recoveryDigest => text()();
  @override
  Set<Column> get primaryKey => {slot};
}

class StaffAccounts extends Table {
  TextColumn get id => text()();
  TextColumn get churchId => text()();
  TextColumn get username => text()();
  TextColumn get role => text()();
  TextColumn get verifier => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {churchId, username},
  ];
}

class AccessAttempts extends Table {
  TextColumn get scope => text()();
  IntColumn get failures => integer()();
  IntColumn get blockedUntil => integer()();
  @override
  Set<Column> get primaryKey => {scope};
}

class People extends Table {
  TextColumn get id => text()();
  TextColumn get churchId => text()();
  TextColumn get campusId => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get nameKey => text()();
  TextColumn get kind => text()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get contact => text().nullable()();
  TextColumn get registrationNotice => text()();
  DateTimeColumn get registeredAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  TextColumn get qrDigest => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {churchId, code},
    {churchId, qrDigest},
  ];
}

class FaceChoices extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get actorId => text().references(StaffAccounts, #id)();
  TextColumn get policyVersion => text()();
  TextColumn get decision => text()();
  DateTimeColumn get recordedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class WorshipOccurrences extends Table {
  TextColumn get id => text()();
  TextColumn get churchId => text()();
  TextColumn get campusId => text()();
  TextColumn get name => text()();
  TextColumn get zone => text()();
  TextColumn get localDate => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime()();
  DateTimeColumn get checkInStartsAt => dateTime().nullable()();
  DateTimeColumn get checkInEndsAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();

  @override
  Set<Column> get primaryKey => {id};
}

class AttendanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get occurrenceId => text().references(WorshipOccurrences, #id)();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get method => text()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {occurrenceId, personId};
}

class AttendanceReversals extends Table {
  TextColumn get occurrenceId => text().references(WorshipOccurrences, #id)();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get actorId => text().references(StaffAccounts, #id)();
  TextColumn get reason => text()();
  DateTimeColumn get reversedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {occurrenceId, personId};
}

class KioskAssignments extends Table {
  IntColumn get slot =>
      integer().customConstraint('NOT NULL CHECK (slot = 1)')();
  TextColumn get occurrenceId => text().references(WorshipOccurrences, #id)();
  TextColumn get actorId => text().references(StaffAccounts, #id)();
  IntColumn get actorRevision => integer()();

  @override
  Set<Column> get primaryKey => {slot};
}

@DriftDatabase(
  tables: [
    AuditEntries,
    OutboxEntries,
    LocalInstallations,
    StaffAccounts,
    AccessAttempts,
    People,
    FaceChoices,
    WorshipOccurrences,
    AttendanceRecords,
    AttendanceReversals,
    KioskAssignments,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  factory LocalDatabase.encrypted(File file, String key) {
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(key)) {
      throw const FormatException('Invalid device storage key.');
    }
    return LocalDatabase(
      NativeDatabase.createInBackground(
        file,
        logStatements: false,
        setup: (database) {
          database.execute("PRAGMA cipher = 'chacha20'");
          final cipher = database.select('PRAGMA cipher');
          if (cipher.isEmpty || cipher.single.values.single != 'chacha20') {
            throw StateError('Required SQLite cipher unavailable.');
          }
          database.execute("PRAGMA key = '$key'");
          // Read before doing anything that could modify the store.
          database.select('SELECT name FROM sqlite_master LIMIT 1');
          database.execute('PRAGMA foreign_keys = ON');
          database.execute('PRAGMA synchronous = FULL');
          database.execute('PRAGMA temp_store = MEMORY');
        },
      ),
    );
  }

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || from > 6 || to != 7) {
        throw StateError('Unsupported local storage migration.');
      }
      await transaction(() async {
        if (from < 3) {
          if (from == 1) await migrator.createTable(outboxEntries);
          await migrator.addColumn(auditEntries, auditEntries.churchId);
          await migrator.addColumn(auditEntries, auditEntries.actorId);
          await migrator.addColumn(auditEntries, auditEntries.subjectId);
          for (final table in <TableInfo>[
            localInstallations,
            staffAccounts,
            accessAttempts,
            people,
            faceChoices,
          ]) {
            await migrator.createTable(table);
          }
        }
        if (from < 4) {
          await migrator.createTable(worshipOccurrences);
          await migrator.createTable(attendanceRecords);
        }
        if (from < 5) await migrator.createTable(attendanceReversals);
        if (from >= 4 && from < 6) {
          await migrator.addColumn(
            worshipOccurrences,
            worshipOccurrences.checkInStartsAt,
          );
          await migrator.addColumn(
            worshipOccurrences,
            worshipOccurrences.checkInEndsAt,
          );
        }
        await migrator.createTable(kioskAssignments);
        await customStatement('PRAGMA user_version = 7');
      });
    },
  );

  Future<void> verifyOpen() async {
    await customSelect('SELECT 1 FROM audit_entries LIMIT 1').get();
  }
}
