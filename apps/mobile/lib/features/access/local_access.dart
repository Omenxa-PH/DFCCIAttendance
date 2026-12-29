import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../foundation/device_services.dart';
import '../../storage/local_database.dart';
import '../../storage/local_repositories.dart';

enum StaffRole { administrator, registrar }

class AccessFailure implements Exception {
  const AccessFailure(this.message);
  final String message;
}

String randomSecret([int count = 32]) {
  final random = Random.secure();
  return base64Url
      .encode(List.generate(count, (_) => random.nextInt(256)))
      .replaceAll('=', '');
}

String secretDigest(String value) =>
    crypto.sha256.convert(utf8.encode(value)).toString();

bool sameSecret(String left, String right) {
  if (left.length != right.length) return false;
  var difference = 0;
  for (var i = 0; i < left.length; i++) {
    difference |= left.codeUnitAt(i) ^ right.codeUnitAt(i);
  }
  return difference == 0;
}

class PasswordVerifier {
  const PasswordVerifier();
  static const _iterations = 600000;

  Future<String> create(String password) async {
    final salt = randomSecret(24);
    return 'pbkdf2-sha256:$_iterations:$salt:${await _derive(password, salt)}';
  }

  Future<bool> check(String password, String record) async {
    final fields = record.split(':');
    if (fields.length != 4 ||
        fields[0] != 'pbkdf2-sha256' ||
        fields[1] != '$_iterations') {
      return false;
    }
    return sameSecret(fields[3], await _derive(password, fields[2]));
  }

  Future<String> _derive(String password, String salt) =>
      compute((input) async {
        final algorithm = Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: _iterations,
          bits: 256,
        );
        final key = await algorithm.deriveKey(
          secretKey: SecretKey(utf8.encode(input.$1)),
          nonce: base64Url.decode(input.$2),
        );
        return base64Url.encode(await key.extractBytes());
      }, (password, salt));
}

final class StaffSession {
  StaffSession._(StaffAccount row, this.campusId)
    : id = row.id,
      churchId = row.churchId,
      username = row.username,
      role = StaffRole.values.byName(row.role),
      revision = row.revision;

  final String id, churchId, campusId, username;
  final StaffRole role;
  final int revision;
}

final class LocalAccess {
  LocalAccess(this.database, this.clock, this.ids, this.passwords)
    : _audit = LocalAuditRepository(database, clock, ids);

  final LocalDatabase database;
  final Clock clock;
  final IdSource ids;
  final PasswordVerifier passwords;
  final AuditRepository _audit;
  final _idle = Stopwatch()..start();
  StaffSession? _session;
  int _lockGeneration = 0;
  static const idleLimit = Duration(minutes: 5);
  static const _threshold = 5;
  static const _cooldown = Duration(seconds: 60);

  Future<bool> isConfigured() async => await _installation() != null;

  Future<LocalInstallation?> _installation() =>
      database.select(database.localInstallations).getSingleOrNull();

  static String _username(String raw) {
    final value = raw.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9][a-z0-9._-]{2,39}$').hasMatch(value)) {
      throw const AccessFailure(
        'Use 3–40 letters, numbers, dots, underscores or dashes for the username.',
      );
    }
    return value;
  }

  static void _password(String value) {
    if (value.runes.length < 8 || value.length > 256 || value.trim().isEmpty) {
      throw const AccessFailure('Use a passphrase of 8–256 characters.');
    }
  }

  static String _label(String value) {
    final clean = value.trim();
    if (clean.isEmpty || clean.length > 120) {
      throw const AccessFailure(
        'Enter a church and campus name of up to 120 characters.',
      );
    }
    return clean;
  }

  Future<void> setup({
    required String churchName,
    required String campusName,
    required String zone,
    required String username,
    required String password,
    required String recovery,
  }) async {
    final church = _label(churchName), campus = _label(campusName);
    final login = _username(username);
    _password(password);
    if (!tz.timeZoneDatabase.locations.containsKey(zone) && zone != 'UTC') {
      throw const AccessFailure(
        'Choose a valid time zone, such as Asia/Manila.',
      );
    }
    _validateRecovery(recovery);
    final verifier = await passwords.create(password);
    await database.transaction(() async {
      if (await isConfigured()) {
        throw const AccessFailure('This device is already configured.');
      }
      final churchId = ids.next();
      await database
          .into(database.localInstallations)
          .insert(
            LocalInstallationsCompanion.insert(
              slot: const Value(1),
              churchId: churchId,
              churchName: church,
              campusId: ids.next(),
              campusName: campus,
              deviceId: ids.next(),
              timeZone: zone,
              recoveryDigest: secretDigest(recovery),
            ),
          );
      await database
          .into(database.staffAccounts)
          .insert(
            StaffAccountsCompanion.insert(
              id: ids.next(),
              churchId: churchId,
              username: login,
              role: StaffRole.administrator.name,
              verifier: verifier,
            ),
          );
      await _audit.record('installation.setup', churchId: churchId);
    });
  }

  void lock() {
    _session = null;
    _lockGeneration++;
  }

  void noteActivity() {
    if (_session != null && _idle.elapsed < idleLimit) _idle.reset();
  }

  Future<StaffSession> unlock(String username, String password) async {
    final generation = _lockGeneration;
    final result = await database.transaction(() async {
      await _ensureAllowed('unlock');
      final install = await _installation();
      if (install == null) {
        throw const AccessFailure('Set up this device before signing in.');
      }
      final row =
          await (database.select(database.staffAccounts)..where(
                (t) =>
                    t.churchId.equals(install.churchId) &
                    t.username.equals(username.trim().toLowerCase()),
              ))
              .getSingleOrNull();
      // Perform the same KDF work even when the account is unknown.
      final matches =
          password.length <= 256 &&
          await passwords.check(
            password,
            row?.verifier ?? 'pbkdf2-sha256:600000:AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA:AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
          );
      if (row == null || !row.active || !matches) {
        await _failure('unlock');
        return null;
      }
      await _clear('unlock');
      return StaffSession._(row, install.campusId);
    });
    if (result == null) {
      throw const AccessFailure('The username or passphrase is incorrect.');
    }
    if (generation != _lockGeneration) {
      throw const AccessFailure('Sign in again to continue.');
    }
    _session = result;
    _idle.reset();
    return result;
  }

  Future<StaffAccount> require(
    StaffSession session, {
    bool administrator = false,
  }) async {
    if (!identical(_session, session) || _idle.elapsed >= idleLimit) {
      throw const AccessFailure('Unlock staff access to continue.');
    }
    final row =
        await (database.select(database.staffAccounts)..where(
              (t) =>
                  t.id.equals(session.id) & t.churchId.equals(session.churchId),
            ))
            .getSingleOrNull();
    if (!identical(_session, session) ||
        _idle.elapsed >= idleLimit ||
        row == null ||
        !row.active ||
        row.revision != session.revision ||
        row.role != session.role.name ||
        (administrator && session.role != StaffRole.administrator)) {
      throw const AccessFailure('You do not have access to this action.');
    }
    return row;
  }

  Future<void> createRegistrar(
    StaffSession session,
    String username,
    String password,
  ) async {
    await require(session, administrator: true);
    final login = _username(username);
    _password(password);
    final verifier = await passwords.create(password);
    await database.transaction(() async {
      await require(session, administrator: true);
      final existing =
          await (database.select(database.staffAccounts)..where(
                (t) =>
                    t.churchId.equals(session.churchId) &
                    t.username.equals(login),
              ))
              .getSingleOrNull();
      if (existing != null) {
        throw const AccessFailure('That username is already in use.');
      }
      await database
          .into(database.staffAccounts)
          .insert(
            StaffAccountsCompanion.insert(
              id: ids.next(),
              churchId: session.churchId,
              username: login,
              role: StaffRole.registrar.name,
              verifier: verifier,
            ),
          );
      await _audit.record(
        'staff.registrar_created',
        churchId: session.churchId,
        actorId: session.id,
      );
    });
  }

  Future<List<({String id, String username, bool active})>> registrars(
    StaffSession session,
  ) async {
    await require(session, administrator: true);
    final rows =
        await (database.select(database.staffAccounts)
              ..where(
                (t) =>
                    t.churchId.equals(session.churchId) &
                    t.role.equals(StaffRole.registrar.name),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.username)]))
            .get();
    await require(session, administrator: true);
    return rows
        .map((r) => (id: r.id, username: r.username, active: r.active))
        .toList();
  }

  Future<void> revokeRegistrar(StaffSession session, String id) =>
      database.transaction(() async {
        await require(session, administrator: true);
        final row =
            await (database.select(database.staffAccounts)..where(
                  (t) =>
                      t.id.equals(id) &
                      t.churchId.equals(session.churchId) &
                      t.role.equals(StaffRole.registrar.name),
                ))
                .getSingleOrNull();
        if (row == null || !row.active) {
          throw const AccessFailure('That registrar is unavailable.');
        }
        await (database.update(
          database.staffAccounts,
        )..where((t) => t.id.equals(row.id))).write(
          StaffAccountsCompanion(
            active: const Value(false),
            revision: Value(row.revision + 1),
          ),
        );
        await _audit.record(
          'staff.registrar_revoked',
          churchId: session.churchId,
          actorId: session.id,
          subjectId: id,
        );
      });

  static void _validateRecovery(String value) {
    if (!RegExp(r'^[a-zA-Z0-9_-]{43}$').hasMatch(value)) {
      throw const AccessFailure('Use the full device recovery key.');
    }
  }

  Future<void> recover(
    String recovery,
    String newPassword,
    String replacementKey,
  ) async {
    _password(newPassword);
    _validateRecovery(replacementKey);
    if (sameSecret(recovery, replacementKey)) {
      throw const AccessFailure('Generate a new recovery key.');
    }
    final recovered = await database.transaction(() async {
      await _ensureAllowed('recovery');
      final install = await _installation();
      if (install == null ||
          recovery.length != 43 ||
          !sameSecret(secretDigest(recovery), install.recoveryDigest)) {
        await _failure('recovery');
        return false;
      }
      final admin =
          await (database.select(database.staffAccounts)..where(
                (t) =>
                    t.churchId.equals(install.churchId) &
                    t.role.equals(StaffRole.administrator.name),
              ))
              .getSingle();
      final verifier = await passwords.create(newPassword);
      await (database.update(
        database.staffAccounts,
      )..where((t) => t.id.equals(admin.id))).write(
        StaffAccountsCompanion(
          verifier: Value(verifier),
          revision: Value(admin.revision + 1),
        ),
      );
      await database
          .update(database.localInstallations)
          .write(
            LocalInstallationsCompanion(
              recoveryDigest: Value(secretDigest(replacementKey)),
            ),
          );
      await _clear('recovery');
      await _clear('unlock');
      await _audit.record(
        'staff.administrator_recovered',
        churchId: install.churchId,
        subjectId: admin.id,
      );
      return true;
    });
    if (!recovered) throw const AccessFailure('The recovery key is incorrect.');
    lock();
  }

  Future<AccessAttempt?> _attempt(String scope) => (database.select(
    database.accessAttempts,
  )..where((t) => t.scope.equals(scope))).getSingleOrNull();

  Future<void> _ensureAllowed(String scope) async {
    final row = await _attempt(scope);
    if (row != null && row.blockedUntil > clock.now().millisecondsSinceEpoch) {
      throw const AccessFailure(
        'Too many attempts. Try again after the wait period.',
      );
    }
  }

  Future<void> _failure(String scope) async {
    final row = await _attempt(scope);
    final failures = (row?.failures ?? 0) + 1;
    await database
        .into(database.accessAttempts)
        .insertOnConflictUpdate(
          AccessAttemptsCompanion.insert(
            scope: scope,
            failures: failures >= _threshold ? 0 : failures,
            blockedUntil: failures >= _threshold
                ? clock.now().add(_cooldown).millisecondsSinceEpoch
                : 0,
          ),
        );
  }

  Future<void> _clear(String scope) async {
    await (database.delete(
      database.accessAttempts,
    )..where((t) => t.scope.equals(scope))).go();
  }
}

String accessMessage(Object error) => switch (error) {
  AccessFailure(:final message) => message,
  _ => 'The local operation could not finish. Try again.',
};
