import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oneflock/features/access/local_access.dart';
import 'package:oneflock/features/people/local_people.dart';
import 'package:oneflock/foundation/device_services.dart';
import 'package:oneflock/storage/local_database.dart';
import 'package:timezone/data/latest.dart' as zones;

class TestClock implements Clock {
  DateTime time = DateTime.utc(2026, 12, 28);
  @override
  DateTime now() => time;
}

class TestPasswords extends PasswordVerifier {
  const TestPasswords();
  @override
  Future<String> create(String password) async => secretDigest(password);
  @override
  Future<bool> check(String password, String record) async =>
      record == secretDigest(password);
}

void main() {
  zones.initializeTimeZones();
  const originalPassword = 'synthetic first passphrase';
  const replacementPassword = 'synthetic changed passphrase';
  late LocalDatabase database;
  late TestClock clock;
  late LocalAccess access;
  late LocalPeople people;
  late String recovery;

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    clock = TestClock();
    access = LocalAccess(
      database,
      clock,
      RandomIdSource(),
      const TestPasswords(),
    );
    people = LocalPeople(access);
    recovery = randomSecret();
    await access.setup(
      churchName: 'Sample church',
      campusName: 'Sample campus',
      zone: 'Asia/Manila',
      username: 'admin',
      password: originalPassword,
      recovery: recovery,
    );
  });
  tearDown(() => database.close());

  test(
    'one installation, preserved scope, throttled unlock and rotating recovery',
    () async {
      expect(await access.isConfigured(), isTrue);
      final original = await database
          .select(database.localInstallations)
          .getSingle();
      await expectLater(
        access.setup(
          churchName: 'Other church',
          campusName: 'Other campus',
          zone: 'Asia/Manila',
          username: 'other',
          password: originalPassword,
          recovery: randomSecret(),
        ),
        throwsA(isA<AccessFailure>()),
      );
      for (var i = 0; i < 5; i++) {
        await expectLater(
          access.unlock('admin', 'wrong'),
          throwsA(isA<AccessFailure>()),
        );
      }
      final restarted = LocalAccess(
        database,
        clock,
        RandomIdSource(),
        const TestPasswords(),
      );
      await expectLater(
        restarted.unlock('admin', originalPassword),
        throwsA(
          isA<AccessFailure>().having(
            (f) => f.message,
            'message',
            contains('Too many'),
          ),
        ),
      );
      clock.time = clock.time.add(const Duration(seconds: 61));
      final first = await restarted.unlock('admin', originalPassword);
      final nextRecovery = randomSecret();
      await restarted.recover(recovery, replacementPassword, nextRecovery);
      await expectLater(
        restarted.require(first),
        throwsA(isA<AccessFailure>()),
      );
      await expectLater(
        restarted.recover(recovery, originalPassword, randomSecret()),
        throwsA(isA<AccessFailure>()),
      );
      await expectLater(
        restarted.unlock('admin', originalPassword),
        throwsA(isA<AccessFailure>()),
      );
      final renewed = await restarted.unlock('admin', replacementPassword);
      expect(renewed.churchId, original.churchId);
      expect(renewed.campusId, original.campusId);
      expect(
        (await database.select(database.localInstallations).getSingle())
            .recoveryDigest,
        secretDigest(nextRecovery),
      );
    },
  );

  test('revoked and locked sessions cannot read, and registrar cannot grant access', () async {
    final admin = await access.unlock('admin', originalPassword);
    await access.createRegistrar(admin, 'volunteer', replacementPassword);
    final id = (await access.registrars(admin)).single.id;
    final otherAccess = LocalAccess(
      database,
      clock,
      RandomIdSource(),
      const TestPasswords(),
    );
    final registrar = await otherAccess.unlock(
      'volunteer',
      replacementPassword,
    );
    final registrarPeople = LocalPeople(otherAccess);
    await expectLater(
      otherAccess.createRegistrar(registrar, 'another', originalPassword),
      throwsA(isA<AccessFailure>()),
    );
    expect(await registrarPeople.search(registrar, ''), isEmpty);
    await access.revokeRegistrar(admin, id);
    await expectLater(
      registrarPeople.search(registrar, ''),
      throwsA(isA<AccessFailure>()),
    );
    await expectLater(
      otherAccess.unlock('volunteer', replacementPassword),
      throwsA(isA<AccessFailure>()),
    );
    access.lock();
    await expectLater(people.search(admin, ''), throwsA(isA<AccessFailure>()));
  });

  test('voluntary registration, duplicate review, conversion, QR rotation and face withdrawal', () async {
    final session = await access.unlock('admin', originalPassword);
    Future<PeopleData> save({
      String code = 'S-01',
      bool agreed = true,
      PeopleData? previous,
      bool active = true,
      Set<String> reviewed = const {},
    }) => people.save(
      session,
      name: 'Synthetic Namesake',
      code: code,
      contact: '',
      kind: previous == null ? PersonKind.visitor : PersonKind.member,
      active: active,
      agreed: agreed,
      previous: previous,
      reviewedIds: reviewed,
    );
    await expectLater(save(agreed: false), throwsA(isA<AccessFailure>()));
    expect(await people.search(session, ''), isEmpty);
    final visitor = await save();
    expect(visitor.contact, isNull);
    await expectLater(save(), throwsA(isA<AccessFailure>()));
    await expectLater(
      save(code: 'S-02'),
      throwsA(isA<ProfileReviewRequired>()),
    );
    await expectLater(
      people.save(
        session,
        name: 'Synthetic Namesak',
        code: 'S-09',
        contact: '',
        kind: PersonKind.visitor,
        active: true,
        agreed: true,
      ),
      throwsA(isA<ProfileReviewRequired>()),
    );
    final namesake = await save(code: 'S-02', reviewed: {visitor.id});
    expect(namesake.id, isNot(visitor.id));
    final converted = await save(previous: visitor);
    expect(converted.id, visitor.id);
    expect(converted.kind, 'member');
    final qr = await people.replaceQr(session, visitor.id);
    final freshQr = await people.replaceQr(session, visitor.id);
    expect(await people.resolveQr(session, qr), isNull);
    expect((await people.resolveQr(session, freshQr))?.id, visitor.id);
    expect(await people.resolveQr(session, 'S-01'), isNull);
    await people.recordFaceChoice(session, visitor.id, FacePreference.declined);
    await people.recordFaceChoice(
      session,
      visitor.id,
      FacePreference.withdrawn,
    );
    expect(
      await people.faceChoice(session, visitor.id),
      FacePreference.withdrawn,
    );
    final found = (await people.search(session, 'S-01')).single;
    await save(previous: found, active: false);
    expect(await people.resolveQr(session, freshQr), isNull);
    expect(await people.search(session, '%'), isEmpty);
    expect((await database.select(database.faceChoices).get()).length, 2);
    expect((await database.select(database.outboxEntries).get()), isEmpty);
  });

  test(
    'real password verifier uses unique salts and rejects mismatches',
    () async {
      const verifier = PasswordVerifier();
      final first = await verifier.create(originalPassword);
      final second = await verifier.create(originalPassword);
      expect(first, isNot(second));
      expect(first, isNot(contains(originalPassword)));
      expect(await verifier.check(originalPassword, first), isTrue);
      expect(await verifier.check(replacementPassword, first), isFalse);
    },
  );

  test('a foreign-campus profile cannot be read or modified', () async {
    final session = await access.unlock('admin', originalPassword);
    final row = PeopleCompanion.insert(
      id: 'foreign-person',
      churchId: 'foreign-church',
      campusId: 'foreign-campus',
      code: 'F-01',
      name: 'Synthetic other campus',
      nameKey: 'synthetic other campus',
      kind: 'member',
      registrationNotice: 'test',
      registeredAt: clock.now(),
      qrDigest: const Value(null),
    );
    await database.into(database.people).insert(row);
    expect(await people.search(session, ''), isEmpty);
    await expectLater(
      people.replaceQr(session, 'foreign-person'),
      throwsA(isA<AccessFailure>()),
    );
  });
}
