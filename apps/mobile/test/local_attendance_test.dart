import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oneflock/features/access/local_access.dart';
import 'package:oneflock/features/attendance/local_attendance.dart';
import 'package:oneflock/features/people/local_people.dart';
import 'package:oneflock/foundation/device_services.dart';
import 'package:oneflock/storage/local_database.dart';
import 'package:timezone/data/latest.dart' as zones;

import 'phase04_test.dart' show TestClock, TestPasswords;

void main() {
  zones.initializeTimeZones();

  test('T06 T09–T14 T18 T21 · local attendance enforces boundaries, confirmation methods and deduplication', () async {
    final db = LocalDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final clock = TestClock()..time = DateTime.utc(2026, 12, 28, 15, 30);
    final access = LocalAccess(
      db,
      clock,
      RandomIdSource(),
      const TestPasswords(),
    );
    final people = LocalPeople(access);
    final attendance = LocalAttendance(access, people);
    const password = 'synthetic attendance passphrase';
    await access.setup(
      churchName: 'Sample church',
      campusName: 'Sample campus',
      zone: 'Asia/Manila',
      username: 'admin',
      password: password,
      recovery: randomSecret(),
    );
    var session = await access.unlock('admin', password);
    final person = await people.save(
      session,
      name: 'Sample visitor',
      code: 'V-01',
      kind: PersonKind.visitor,
      active: true,
      contact: '',
      agreed: true,
    );
    final staleQr = await people.replaceQr(session, person.id);
    final validQr = await people.replaceQr(session, person.id);
    final opening = clock.time.add(const Duration(minutes: 15));
    final closing = opening.add(const Duration(hours: 2));
    await attendance.schedule(session, 'Evening worship', opening, closing);
    await attendance.schedule(session, 'Second gathering', opening, closing);
    final services = await attendance.occurrences(session);
    final first = services.singleWhere((s) => s.name == 'Evening worship');
    final second = services.singleWhere((s) => s.name == 'Second gathering');
    expect(first.localDate, '2026-12-28');
    Future<CheckInOutcome> save(
      WorshipOccurrence service,
      AttendanceMethod method, [
      String? token,
    ]) => attendance.confirm(
      session,
      occurrenceId: service.id,
      personId: person.id,
      method: method,
      qrToken: token,
    );
    final denied = throwsA(isA<AccessFailure>());
    await attendance.transition(session, first.id, OccurrenceStatus.open);
    await expectLater(save(first, AttendanceMethod.manual), denied);
    clock.time = opening;
    await expectLater(save(first, AttendanceMethod.face), denied);
    await expectLater(save(first, AttendanceMethod.qr, staleQr), denied);
    expect(await attendance.count(session, first.id), 0);
    final race = await Future.wait([
      save(first, AttendanceMethod.qr, validQr),
      save(first, AttendanceMethod.manual),
    ]);
    expect(race, unorderedEquals(CheckInOutcome.values));
    await attendance.transition(session, second.id, OccurrenceStatus.open);
    clock.time = closing;
    await expectLater(save(second, AttendanceMethod.manual), denied);
    clock.time = closing.subtract(const Duration(minutes: 1));
    await db.customStatement("""
      CREATE TRIGGER test_audit_failure BEFORE INSERT ON audit_entries
      WHEN NEW.action = 'attendance.recorded'
      BEGIN SELECT RAISE(ABORT, 'synthetic audit failure'); END
    """);
    await expectLater(save(second, AttendanceMethod.manual), throwsA(anything));
    expect(await attendance.count(session, second.id), 0);
    await db.customStatement('DROP TRIGGER test_audit_failure');

    expect(
      await save(second, AttendanceMethod.manual),
      CheckInOutcome.recorded,
    );
    await attendance.transition(session, second.id, OccurrenceStatus.closed);
    expect(
      await save(second, AttendanceMethod.manual),
      CheckInOutcome.alreadyRecorded,
    );
    expect(await attendance.count(session, first.id), 1);
    expect(await attendance.count(session, second.id), 1);
    await expectLater(
      attendance.reverse(session, first.id, person.id, ' '),
      denied,
    );
    expect(
      await attendance.reverse(session, first.id, person.id, 'Wrong service'),
      isTrue,
    );
    expect(
      await attendance.reverse(session, first.id, person.id, 'Repeated tap'),
      isFalse,
    );
    final history = await attendance.history(session, first.id);
    expect(history.single.reversal?.reason, 'Wrong service');
    expect(history.single.reversal?.actorId, session.id);
    expect(
      await save(first, AttendanceMethod.manual),
      CheckInOutcome.alreadyRecorded,
    );
    expect(await attendance.count(session, first.id), 0);
    expect(await attendance.count(session, second.id), 1);
    await attendance.schedule(session, 'Window override', opening, closing);
    var override = (await attendance.occurrences(session))
        .singleWhere((service) => service.name == 'Window override');
    clock.time = closing;
    await attendance.startCheckInNow(
      session,
      override.id,
      const Duration(minutes: 30),
    );
    override = (await attendance.occurrences(session))
        .singleWhere((service) => service.id == override.id);
    expect(override.startsAt.toUtc(), opening);
    expect(override.endsAt.toUtc(), closing);
    expect(override.checkInBlock(clock.time), isNull);
    expect(
      override.checkInBlock(clock.time.add(const Duration(minutes: 30))),
      isNotNull,
    );
    expect((await attendance.publicEntry()).kiosk?.service.id, override.id);
    access.lock();
    await expectLater(attendance.history(session, override.id), denied);
    final restored = await LocalAttendance(access, people).publicEntry();
    expect(restored.configured, isTrue);
    expect(restored.kiosk?.service.id, override.id);
    final kiosk = restored.kiosk!;
    await expectLater(kiosk.confirmQr(staleQr), denied);
    final interrupted = kiosk.confirmQr(validQr);
    kiosk.reset();
    await expectLater(interrupted, denied);
    expect(await kiosk.confirmQr(validQr), CheckInOutcome.recorded);
    expect(await kiosk.confirmQr(validQr), CheckInOutcome.alreadyRecorded);
    await expectLater(
      kiosk.register(
        name: 'Sample visitor',
        code: 'UNUSED-01',
        kind: PersonKind.visitor,
        agreed: true,
      ),
      throwsA(
        isA<AccessFailure>().having(
          (error) => error.message,
          'message',
          'Ask a volunteer to complete registration.',
        ),
      ),
    );
    await expectLater(
      kiosk.register(
        name: 'Different newcomer',
        code: 'NEW-01',
        kind: PersonKind.visitor,
        agreed: false,
      ),
      denied,
    );
    await kiosk.register(
      name: 'Different newcomer',
      code: 'NEW-01',
      kind: PersonKind.visitor,
      agreed: true,
    );
    await kiosk.register(
      name: 'Another member',
      code: 'NEW-02',
      kind: PersonKind.member,
      agreed: true,
    );
    kiosk.close();
    await expectLater(kiosk.confirmQr(validQr), denied);
    session = await access.unlock('admin', password);
    expect(await attendance.count(session, override.id), 1);
    expect((await people.search(session, 'NEW-01')).single.kind, 'visitor');
    expect((await people.search(session, 'NEW-02')).single.kind, 'member');
    clock.time = clock.time.add(const Duration(minutes: 30));
    expect((await attendance.publicEntry()).kiosk, isNull);
    clock.time = closing;
    final audit = await db.select(db.auditEntries).get();
    expect(
      audit.where((row) => row.action == 'attendance.recorded'),
      hasLength(3),
    );
    expect(
      audit.where((row) => row.action == 'attendance.reversed'),
      hasLength(1),
    );
    await expectLater(
      access.createRegistrar(session, 'registrar', 'seven77'),
      denied,
    );
    await access.createRegistrar(session, 'registrar', 'sample08');
    final registrar = await access.unlock('registrar', 'sample08');
    await expectLater(attendance.history(registrar, first.id), denied);
    await expectLater(
      attendance.reverse(registrar, second.id, person.id, 'Wrong service'),
      denied,
    );
    await expectLater(
      attendance.startCheckInNow(
        registrar,
        override.id,
        const Duration(minutes: 30),
      ),
      denied,
    );
    access.lock();
    await expectLater(save(first, AttendanceMethod.manual), denied);
  });
}
