import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../storage/local_database.dart';
import '../../storage/local_repositories.dart';
import '../access/local_access.dart';
import '../people/local_people.dart';

enum AttendanceMethod { manual, qr, face }

enum CheckInOutcome { recorded, alreadyRecorded }

enum OccurrenceStatus { scheduled, open, closed, canceled }

extension CheckInWindow on WorshipOccurrence {
  DateTime get opensAt => checkInStartsAt ?? startsAt;
  DateTime get closesAt => checkInEndsAt ?? endsAt;

  String? checkInBlock(DateTime time) {
    if (status != OccurrenceStatus.open.name) {
      return 'Check-in is not open for this service.';
    }
    if (time.isBefore(opensAt)) return 'The check-in window has not started.';
    if (!time.isBefore(closesAt)) return 'The check-in window has ended.';
    return null;
  }
}

final class ServiceKiosk {
  ServiceKiosk._(
    this.service,
    this.churchName,
    this.campusName,
    this._save,
    this._register,
  );

  final WorshipOccurrence service;
  final String churchName, campusName;
  final Future<CheckInOutcome> Function(ServiceKiosk, String) _save;
  final Future<void> Function(ServiceKiosk, String, String, PersonKind, bool)
  _register;
  bool _active = true;
  int _generation = 0;

  Future<CheckInOutcome> confirmQr(String token) => _save(this, token);

  Future<void> register({
    required String name,
    required String code,
    required PersonKind kind,
    required bool agreed,
  }) => _register(this, name, code, kind, agreed);

  void reset() => _generation++;

  void close() => _active = false;
}

class LocalAttendance {
  LocalAttendance(this.access, this.people)
    : _audit = LocalAuditRepository(access.database, access.clock, access.ids);

  final LocalAccess access;
  final LocalPeople people;
  final LocalAuditRepository _audit;
  LocalDatabase get _db => access.database;

  Expression<bool> _scope($WorshipOccurrencesTable row, StaffSession session) =>
      row.churchId.equals(session.churchId) &
      row.campusId.equals(session.campusId);

  Future<List<WorshipOccurrence>> occurrences(StaffSession session) async {
    await access.require(session);
    return (_db.select(_db.worshipOccurrences)
          ..where((row) => _scope(row, session))
          ..orderBy([(row) => OrderingTerm.desc(row.startsAt)])
          ..limit(100))
        .get();
  }

  Future<LocalInstallation> installation(StaffSession session) async {
    await access.require(session);
    return _db.select(_db.localInstallations).getSingle();
  }

  Future<tz.Location> serviceZone(StaffSession session) async =>
      tz.getLocation((await installation(session)).timeZone);

  Future<void> schedule(
    StaffSession session,
    String name,
    DateTime startsAt,
    DateTime endsAt,
  ) => _db.transaction(() async {
    await access.require(session, administrator: true);
    final label = name.trim();
    if (label.isEmpty || label.length > 100 || !endsAt.isAfter(startsAt)) {
      throw const AccessFailure('Enter a service name and a later end time.');
    }
    final zone = await serviceZone(session);
    final local = tz.TZDateTime.from(startsAt, zone);
    final id = access.ids.next();
    await _db
        .into(_db.worshipOccurrences)
        .insert(
          WorshipOccurrencesCompanion.insert(
            id: id,
            churchId: session.churchId,
            campusId: session.campusId,
            name: label,
            zone: zone.name,
            localDate: local.toIso8601String().split('T').first,
            startsAt: startsAt.toUtc(),
            endsAt: endsAt.toUtc(),
          ),
        );
    await _record(session, 'service.scheduled', id);
  });

  Future<WorshipOccurrence> _selected(StaffSession session, String id) async {
    final occurrence =
        await (_db.select(_db.worshipOccurrences)
              ..where((row) => _scope(row, session) & row.id.equals(id)))
            .getSingleOrNull();
    if (occurrence == null) {
      throw const AccessFailure('Select an available service.');
    }
    return occurrence;
  }

  Future<ServiceKiosk?> transition(
    StaffSession session,
    String id,
    OccurrenceStatus next,
  ) => _db.transaction(() async {
    await access.require(
      session,
      administrator: next == OccurrenceStatus.canceled,
    );
    final occurrence = await _selected(session, id);
    final prior = OccurrenceStatus.values.byName(occurrence.status);
    final allowed = switch (next) {
      OccurrenceStatus.open => prior == OccurrenceStatus.scheduled,
      OccurrenceStatus.closed => prior == OccurrenceStatus.open,
      OccurrenceStatus.canceled =>
        prior == OccurrenceStatus.scheduled || prior == OccurrenceStatus.open,
      OccurrenceStatus.scheduled => false,
    };
    if (!allowed) throw const AccessFailure('Refresh the service status.');
    await (_db.update(_db.worshipOccurrences)
          ..where((row) => row.id.equals(id)))
        .write(WorshipOccurrencesCompanion(status: Value(next.name)));
    await _record(session, 'service.${next.name}', id);
    return next == OccurrenceStatus.open
        ? _assignKiosk(session, await _selected(session, id))
        : null;
  });

  Future<ServiceKiosk> startCheckInNow(
    StaffSession session,
    String occurrenceId,
    Duration duration,
  ) => _db.transaction(() async {
    await access.require(session, administrator: true);
    final occurrence = await _selected(session, occurrenceId);
    if (occurrence.status != OccurrenceStatus.scheduled.name &&
        occurrence.status != OccurrenceStatus.open.name) {
      throw const AccessFailure('Select a scheduled or open service.');
    }
    if (duration < const Duration(minutes: 15) ||
        duration > const Duration(hours: 2)) {
      throw const AccessFailure('Set a check-in window of 15 to 120 minutes.');
    }
    final now = access.clock.now().toUtc();
    await access.require(session, administrator: true);
    await (_db.update(
      _db.worshipOccurrences,
    )..where((row) => row.id.equals(occurrenceId))).write(
      WorshipOccurrencesCompanion(
        status: Value(OccurrenceStatus.open.name),
        checkInStartsAt: Value(now),
        checkInEndsAt: Value(now.add(duration)),
      ),
    );
    await _record(session, 'service.check_in_window_set', occurrenceId);
    return _assignKiosk(session, await _selected(session, occurrenceId));
  });

  Future<ServiceKiosk> openKiosk(StaffSession session, String occurrenceId) =>
      _db.transaction(() async {
        await access.require(session);
        final service = await _selected(session, occurrenceId);
        _requireOpen(service);
        return _assignKiosk(session, service);
      });

  Future<ServiceKiosk> _assignKiosk(
    StaffSession session,
    WorshipOccurrence service,
  ) async {
    final scope = await installation(session);
    final assignment = KioskAssignment(
      slot: 1,
      occurrenceId: service.id,
      actorId: session.id,
      actorRevision: session.revision,
    );
    await _db.into(_db.kioskAssignments).insertOnConflictUpdate(assignment);
    await _record(session, 'kiosk.assigned', service.id);
    return _kioskFor(assignment, service, scope);
  }

  Future<({bool configured, String churchName, ServiceKiosk? kiosk})>
  publicEntry() async {
    final scope = await _db.select(_db.localInstallations).getSingleOrNull();
    if (scope == null) {
      return (configured: false, churchName: 'DFCCI', kiosk: null);
    }
    final assignment = await _db.select(_db.kioskAssignments).getSingleOrNull();
    if (assignment == null ||
        !await _kioskActorActive(assignment, scope.churchId)) {
      return (configured: true, churchName: scope.churchName, kiosk: null);
    }
    final service = await _assignedService(assignment, scope);
    return (
      configured: true,
      churchName: scope.churchName,
      kiosk: service == null || service.checkInBlock(access.clock.now()) != null
          ? null
          : _kioskFor(assignment, service, scope),
    );
  }

  ServiceKiosk _kioskFor(
    KioskAssignment assignment,
    WorshipOccurrence service,
    LocalInstallation scope,
  ) => ServiceKiosk._(
    service,
    scope.churchName,
    scope.campusName,
    (kiosk, token) => _confirmKioskQr(assignment, scope, kiosk, token),
    (kiosk, name, code, kind, agreed) {
      final generation = kiosk._generation;
      return people.registerAtKiosk(
        churchId: scope.churchId,
        campusId: scope.campusId,
        actorId: assignment.actorId,
        authorize: () async {
          await _authorizeKiosk(assignment, scope, kiosk, generation);
        },
        name: name,
        code: code,
        kind: kind,
        agreed: agreed,
      );
    },
  );

  Future<WorshipOccurrence?> _assignedService(
    KioskAssignment assignment,
    LocalInstallation scope,
  ) =>
      (_db.select(_db.worshipOccurrences)..where(
            (row) =>
                row.id.equals(assignment.occurrenceId) &
                row.churchId.equals(scope.churchId) &
                row.campusId.equals(scope.campusId),
          ))
          .getSingleOrNull();

  Future<bool> _kioskActorActive(
    KioskAssignment assignment,
    String churchId,
  ) async {
    final row =
        await (_db.select(_db.staffAccounts)..where(
              (staff) =>
                  staff.id.equals(assignment.actorId) &
                  staff.churchId.equals(churchId) &
                  staff.revision.equals(assignment.actorRevision) &
                  staff.active.equals(true),
            ))
            .getSingleOrNull();
    return row != null;
  }

  DateTime _requireOpen(WorshipOccurrence occurrence) {
    final now = access.clock.now().toUtc();
    final blocked = occurrence.checkInBlock(now);
    if (blocked != null) {
      throw AccessFailure(
        '$blocked Ask an administrator to review the service in Services.',
      );
    }
    return now;
  }

  void _requireKiosk(ServiceKiosk kiosk, int generation) {
    if (!kiosk._active || kiosk._generation != generation) {
      throw const AccessFailure('This kiosk session has ended.');
    }
  }

  Future<WorshipOccurrence> _authorizeKiosk(
    KioskAssignment assignment,
    LocalInstallation scope,
    ServiceKiosk kiosk,
    int generation,
  ) async {
    _requireKiosk(kiosk, generation);
    final current = await _db.select(_db.kioskAssignments).getSingleOrNull();
    final service = await _assignedService(assignment, scope);
    if (current != assignment ||
        service == null ||
        !await _kioskActorActive(assignment, scope.churchId)) {
      throw const AccessFailure('Ask a volunteer to restart check-in.');
    }
    _requireOpen(service);
    _requireKiosk(kiosk, generation);
    return service;
  }

  Future<CheckInOutcome> _confirmKioskQr(
    KioskAssignment assignment,
    LocalInstallation scope,
    ServiceKiosk kiosk,
    String token,
  ) {
    final generation = kiosk._generation;
    return _db.transaction(() async {
      final service = await _authorizeKiosk(
        assignment,
        scope,
        kiosk,
        generation,
      );
      final digest = LocalPeople.qrDigestForToken(token);
      final person = digest == null
          ? null
          : await (_db.selectOnly(_db.people)
                  ..addColumns([_db.people.id])
                  ..where(
                    _db.people.churchId.equals(scope.churchId) &
                        _db.people.campusId.equals(scope.campusId) &
                        _db.people.active.equals(true) &
                        _db.people.qrDigest.equals(digest),
                  ))
                .getSingleOrNull();
      if (person == null) {
        throw const AccessFailure(
          'We couldn’t read that check-in card. Ask a volunteer for help.',
        );
      }
      _requireKiosk(kiosk, generation);
      final outcome = await _writeAttendance(
        assignment.actorId,
        service,
        person.read(_db.people.id)!,
        AttendanceMethod.qr,
      );
      _requireKiosk(kiosk, generation);
      return outcome;
    });
  }

  Future<CheckInOutcome> confirm(
    StaffSession session, {
    required String occurrenceId,
    required String personId,
    required AttendanceMethod method,
    String? qrToken,
  }) => _db.transaction(() async {
    await access.require(session);
    if (method == AttendanceMethod.face) {
      throw const AccessFailure(
        'Face check-in is unavailable. Use QR or manual check-in.',
      );
    }
    final occurrence = await _selected(session, occurrenceId);
    final existing =
        await (_db.select(_db.attendanceRecords)..where(
              (row) =>
                  row.occurrenceId.equals(occurrenceId) &
                  row.personId.equals(personId),
            ))
            .getSingleOrNull();
    if (existing != null) return CheckInOutcome.alreadyRecorded;
    final person =
        await (_db.select(_db.people)..where(
              (row) =>
                  row.id.equals(personId) &
                  row.churchId.equals(session.churchId) &
                  row.campusId.equals(session.campusId) &
                  row.active.equals(true),
            ))
            .getSingleOrNull();
    if (person == null) {
      throw const AccessFailure('Select an active profile for this campus.');
    }
    if (method == AttendanceMethod.qr &&
        (qrToken == null ||
            (await people.resolveQr(session, qrToken))?.id != personId)) {
      throw const AccessFailure(
        'That QR is unavailable. Scan again or search manually.',
      );
    }
    await access.require(session);
    return _writeAttendance(session.id, occurrence, personId, method);
  });

  Future<CheckInOutcome> _writeAttendance(
    String actorId,
    WorshipOccurrence occurrence,
    String personId,
    AttendanceMethod method,
  ) async {
    final now = _requireOpen(occurrence);
    final id = access.ids.next();
    final inserted = await _db
        .into(_db.attendanceRecords)
        .insertReturningOrNull(
          AttendanceRecordsCompanion.insert(
            id: id,
            occurrenceId: occurrence.id,
            personId: personId,
            method: method.name,
            recordedAt: now,
          ),
          onConflict: DoNothing(
            target: [
              _db.attendanceRecords.occurrenceId,
              _db.attendanceRecords.personId,
            ],
          ),
        );
    if (inserted == null) return CheckInOutcome.alreadyRecorded;
    await _audit.record(
      'attendance.recorded',
      churchId: occurrence.churchId,
      actorId: actorId,
      subjectId: id,
    );
    return CheckInOutcome.recorded;
  }

  Future<
    List<
      ({
        AttendanceRecord record,
        PeopleData person,
        AttendanceReversal? reversal,
      })
    >
  >
  history(StaffSession session, String occurrenceId) async {
    await access.require(session, administrator: true);
    await _selected(session, occurrenceId);
    final records = _db.attendanceRecords;
    final roster = _db.people;
    final reversals = _db.attendanceReversals;
    final query =
        _db.select(records).join([
            innerJoin(roster, roster.id.equalsExp(records.personId)),
            leftOuterJoin(
              reversals,
              reversals.occurrenceId.equalsExp(records.occurrenceId) &
                  reversals.personId.equalsExp(records.personId),
            ),
          ])
          ..where(
            records.occurrenceId.equals(occurrenceId) &
                roster.churchId.equals(session.churchId) &
                roster.campusId.equals(session.campusId),
          )
          ..orderBy([
            OrderingTerm.desc(records.recordedAt),
            OrderingTerm.asc(roster.code),
          ]);
    final rows = await query.get();
    await access.require(session, administrator: true);
    return rows
        .map(
          (row) => (
            record: row.readTable(records),
            person: row.readTable(roster),
            reversal: row.readTableOrNull(reversals),
          ),
        )
        .toList();
  }

  Future<bool> reverse(
    StaffSession session,
    String occurrenceId,
    String personId,
    String reason,
  ) => _db.transaction(() async {
    await access.require(session, administrator: true);
    await _selected(session, occurrenceId);
    final explanation = reason.trim();
    if (explanation.isEmpty || explanation.length > 240) {
      throw const AccessFailure('Enter a reason up to 240 characters.');
    }
    final record =
        await (_db.select(_db.attendanceRecords)..where(
              (row) =>
                  row.occurrenceId.equals(occurrenceId) &
                  row.personId.equals(personId),
            ))
            .getSingleOrNull();
    if (record == null) {
      throw const AccessFailure('Attendance record unavailable.');
    }
    await access.require(session, administrator: true);
    final inserted = await _db
        .into(_db.attendanceReversals)
        .insertReturningOrNull(
          AttendanceReversalsCompanion.insert(
            occurrenceId: occurrenceId,
            personId: personId,
            actorId: session.id,
            reason: explanation,
            reversedAt: access.clock.now().toUtc(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    if (inserted == null) return false;
    await _record(session, 'attendance.reversed', record.id);
    return true;
  });

  Future<int> count(StaffSession session, String occurrenceId) async {
    await access.require(session, administrator: true);
    await _selected(session, occurrenceId);
    final count = await _db
        .customSelect(
          'SELECT COUNT(*) AS total FROM attendance_records AS attendance '
          'WHERE attendance.occurrence_id = ? AND NOT EXISTS ('
          'SELECT 1 FROM attendance_reversals AS reversal '
          'WHERE reversal.occurrence_id = attendance.occurrence_id '
          'AND reversal.person_id = attendance.person_id)',
          variables: [Variable.withString(occurrenceId)],
          readsFrom: {_db.attendanceRecords, _db.attendanceReversals},
        )
        .getSingle();
    return count.read<int>('total');
  }

  Future<void> _record(StaffSession session, String action, String subject) =>
      _audit.record(
        action,
        churchId: session.churchId,
        actorId: session.id,
        subjectId: subject,
      );
}
