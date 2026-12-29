import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:oneflock/features/access/local_access.dart';
import 'package:oneflock/features/access/access_gate.dart';
import 'package:oneflock/features/attendance/attendance_page.dart';
import 'package:oneflock/features/attendance/kiosk_page.dart';
import 'package:oneflock/features/attendance/local_attendance.dart';
import 'package:oneflock/features/people/local_people.dart';
import 'package:oneflock/storage/local_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oneflock/features/workspace/workspace.dart';
import 'package:oneflock/foundation/device_services.dart';

import 'phase04_test.dart' show TestClock, TestPasswords;

class DesignAttendance extends LocalAttendance {
  DesignAttendance(super.access, super.people, this.scope, this.service);

  final LocalInstallation scope;
  final WorshipOccurrence service;

  @override
  Future<LocalInstallation> installation(StaffSession session) async => scope;

  @override
  Future<List<WorshipOccurrence>> occurrences(StaffSession session) async => [
    service,
  ];
}

class TestCameraUnavailable implements CameraCapability {
  const TestCameraUnavailable();

  @override
  bool get available => false;
}

void main() {
  test('the production camera and verification adapters stay disabled', () {
    expect(
      const DisabledCamera().available,
      const TestCameraUnavailable().available,
    );
    expect(
      const DisabledVerification().availability,
      VerificationAvailability.disabled,
    );
  });

  for (final (size, expected) in [
    (const Size(390, 844), NavigationBar),
    (const Size(1024, 768), NavigationRail),
  ]) {
    testWidgets(
      'workspace navigation at ${size.width.toInt()} logical pixels',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: container.read(workspaceRouterProvider),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(expected), findsOneWidget);

        final navigation = find.byType(expected);
        await tester.tap(
          find.descendant(of: navigation, matching: find.text('Device')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Encrypted storage ready'), findsOneWidget);
        expect(find.text('Face check-in'), findsNothing);
      },
    );
  }
  for (final size in [const Size(390, 844), const Size(1200, 830)]) {
    testWidgets(
      'staff service and welcome flow at ${size.width.toInt()} logical pixels',
      (tester) async {
        zones.initializeTimeZones();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final database = LocalDatabase(NativeDatabase.memory());
        addTearDown(database.close);
        final clock = TestClock();
        final access = LocalAccess(
          database,
          clock,
          RandomIdSource(),
          const TestPasswords(),
        );
        final initialized = await tester.runAsync(() async {
          const password = 'synthetic layout test passphrase';
          await access.setup(
            churchName: 'Sample church',
            campusName: 'Sample campus',
            zone: 'Asia/Manila',
            username: 'admin',
            password: password,
            recovery: randomSecret(),
          );
          final session = await access.unlock('admin', password);
          final scope = await database
              .select(database.localInstallations)
              .getSingle();
          return (session, scope);
        });
        final (session, scope) = initialized!;
        final service = WorshipOccurrence(
          id: 'sample-service',
          churchId: scope.churchId,
          campusId: scope.campusId,
          name: 'Sample worship',
          zone: scope.timeZone,
          localDate: '2026-12-28',
          startsAt: clock.now().subtract(const Duration(minutes: 15)),
          endsAt: clock.now().add(const Duration(hours: 1)),
          status: 'open',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Workspace(
              destination: WorkspaceDestination.today,
              content: AttendancePage(
                attendance: DesignAttendance(
                  access,
                  LocalPeople(access),
                  scope,
                  service,
                ),
                session: session,
                manage: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Today’s service'), findsOneWidget);
        expect(find.text('Staff tools'), findsOneWidget);
        expect(find.text('Scan QR code'), findsNothing);
        await tester.tap(find.text('Review service'));
        await tester.pumpAndSettle();
        expect(find.text('How would you like to check in?'), findsOneWidget);
        expect(find.text('Scan QR code'), findsOneWidget);
        expect(find.text('Ask a volunteer'), findsOneWidget);
        expect(find.text('Face check-in'), findsNothing);
        await tester.ensureVisible(find.text('Scan QR code'));
        await tester.tap(find.text('Scan QR code'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Open QR scanner'), findsOneWidget);
        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Ask a volunteer'));
        await tester.tap(find.text('Ask a volunteer'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Name or person code'), findsOneWidget);
        await LocalPeople(access).save(
          session,
          name: 'Attendance Tester',
          code: 'AT-01',
          kind: PersonKind.visitor,
          active: true,
          contact: '',
          agreed: true,
        );
        await tester.enterText(find.byType(TextField).last, 'Att');
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();
        expect(find.text('Attendance Tester · AT-01'), findsOneWidget);
        expect(find.text('OneFlock'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        final attendance = LocalAttendance(access, LocalPeople(access));
        await attendance.schedule(
          session,
          'Sample worship',
          service.startsAt,
          service.endsAt,
        );
        ServiceKiosk? kiosk;
        await tester.pumpWidget(
          MaterialApp(
            home: Workspace(
              destination: WorkspaceDestination.services,
              content: AttendancePage(
                attendance: attendance,
                session: session,
                manage: true,
                onOpenKiosk: (opened, _) => kiosk = opened,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sample worship'));
        await tester.pumpAndSettle();
        final start = find.text('Start check-in now · 60 min');
        await tester.ensureVisible(start);
        await tester.tap(start);
        await tester.pumpAndSettle();
        expect(kiosk?.service.name, 'Sample worship');
        expect(
          kiosk?.service.closesAt.toUtc(),
          clock.now().add(const Duration(hours: 1)),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        KioskStaffTask? selectedTask;
        await tester.pumpWidget(
          MaterialApp(
            home: KioskPage(
              kiosk: kiosk!,
              clock: clock,
              onStaffSignIn: (task) => selectedTask = task,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final registration = find.text('Register as a member or visitor');
        await tester.ensureVisible(registration);
        await tester.pumpAndSettle();
        await tester.tap(registration);
        await tester.pumpAndSettle();
        expect(selectedTask, isNull);
        expect(find.text('Display name'), findsOneWidget);
        expect(find.text('Passphrase'), findsNothing);
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Sample public visitor');
        await tester.enterText(fields.at(1), 'PUBLIC-01');
        final agreement = find.text('I agree to register for church check-in');
        await tester.ensureVisible(agreement);
        await tester.tap(agreement);
        await tester.pump();
        await tester.tap(find.text('Save profile'));
        await tester.pumpAndSettle();
        expect(
          find.text('Registration was saved on this device.'),
          findsOneWidget,
        );
        expect(find.text('Sample public visitor'), findsNothing);
        expect(
          (await LocalPeople(access).search(session, 'PUBLIC-01')).single.kind,
          'visitor',
        );

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets('cold app entry opens assigned service without staff sign-in', (
    tester,
  ) async {
    zones.initializeTimeZones();
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final clock = TestClock();
    final ids = RandomIdSource();
    final access = LocalAccess(database, clock, ids, const TestPasswords());
    final attendance = LocalAttendance(access, LocalPeople(access));
    await tester.runAsync(() async {
      await access.setup(
        churchName: 'Sample church',
        campusName: 'Sample campus',
        zone: 'Asia/Manila',
        username: 'admin',
        password: 'sample08',
        recovery: randomSecret(),
      );
      final session = await access.unlock('admin', 'sample08');
      await attendance.schedule(
        session,
        'Sample worship',
        clock.now(),
        clock.now().add(const Duration(hours: 1)),
      );
      final service = (await attendance.occurrences(session)).single;
      await attendance.transition(session, service.id, OccurrenceStatus.open);
      (await attendance.openKiosk(session, service.id)).close();
      access.lock();
      await tester.pumpWidget(
        AccessGate(
          database: database,
          clock: clock,
          ids: ids,
          theme: ThemeData(),
        ),
      );
      for (
        var attempt = 0;
        attempt < 30 && find.byType(KioskPage).evaluate().isEmpty;
        attempt++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
    });
    expect(find.byType(KioskPage), findsOneWidget);
    expect(find.text('Scan QR code'), findsOneWidget);
    expect(find.text('Passphrase'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
