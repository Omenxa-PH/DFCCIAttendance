import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oneflock/main.dart' as app;
import 'package:oneflock/features/access/local_access.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path/path.dart' as paths;
import 'package:path_provider/path_provider.dart';

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 160; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
}

Future<void> enter(WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextField, label);
  await waitFor(tester, field);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

Future<void> press(WidgetTester tester, String label) async {
  final matches = find.text(label);
  await waitFor(tester, matches);
  final target = matches.last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline setup, registration and staff lock', (tester) async {
    const password = 'sample08';
    const name = 'Synthetic Offline Visitor';
    app.main();
    await waitFor(tester, find.text('Set up this device'));
    await enter(tester, 'Church name', 'Synthetic integration church');
    await enter(tester, 'Campus name', 'Synthetic campus');
    await enter(tester, 'Staff username', 'sampleadmin');
    await enter(tester, 'Administrator passphrase', password);
    await enter(tester, 'Confirm passphrase', password);
    await press(tester, 'Set up offline');
    await press(tester, 'I saved the key');
    await waitFor(tester, find.text('Welcome to Synthetic integration church'));
    expect(find.text('Passphrase'), findsNothing);
    await press(tester, 'Staff sign-in');
    await enter(tester, 'Staff username', 'sampleadmin');
    await enter(tester, 'Passphrase', password);
    await press(tester, 'Unlock');
    await press(tester, 'People');
    await press(tester, 'Register a person');
    await enter(tester, 'Display name', name);
    await enter(tester, 'Member or visitor code', 'TEST-01');
    await press(tester, 'The person agreed to register');
    await press(tester, 'Save profile');
    await waitFor(tester, find.text('Profile registered.'));
    await tester.runAsync(() async {
      final dir = await getApplicationSupportDirectory();
      final file = File(paths.join(dir.path, 'oneflock.sqlite'));
      expect(latin1.decode(await file.readAsBytes()), isNot(contains(name)));
    });
    final lock = find.byTooltip('Lock staff workspace');
    await tester.tap(lock);
    await tester.pump();
    await waitFor(tester, find.text('Welcome to Synthetic integration church'));
    expect(find.text(name), findsNothing);
    await press(tester, 'Staff sign-in');
    await enter(tester, 'Staff username', 'sampleadmin');
    await enter(tester, 'Passphrase', password);
    await press(tester, 'Unlock');
    await press(tester, 'People');
    await waitFor(tester, find.text(name));
    await press(tester, name);
    await press(tester, 'Face preferences');
    await press(tester, 'Record decline');
    await waitFor(tester, find.text('Face preference recorded.'));
    await press(tester, name);
    await press(tester, 'Issue or replace QR');
    await press(tester, 'Issue QR');
    await waitFor(tester, find.text('Member QR'));
    await press(tester, 'Done');

    await press(tester, 'Today');
    await waitFor(tester, find.text('Today’s service'));
    await waitFor(tester, find.text('Staff tools'));
    await press(tester, 'View worship services');
    await waitFor(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is FilledButton &&
            widget.onPressed != null &&
            widget.child is Text &&
            (widget.child as Text).data == 'Schedule one-time worship service',
      ),
    );
    await press(tester, 'Schedule one-time worship service');
    await enter(tester, 'Service name', 'Synthetic worship');
    await press(tester, 'Continue');
    for (var picker = 0; picker < 3; picker++) {
      await press(tester, 'OK');
      await tester.pump(const Duration(milliseconds: 400));
    }
    await press(tester, 'Schedule service');
    await press(tester, 'Synthetic worship');
    await press(tester, 'Start check-in now · 60 min');
    await waitFor(tester, find.text('Staff sign-in'));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Staff tools'), findsNothing);
    await press(tester, 'Scan QR code');
    await waitFor(tester, find.text('Open QR scanner'));
    await press(tester, 'Cancel');
    await press(tester, 'Staff sign-in');
    await waitFor(tester, find.text('Back to kiosk'));
    await press(tester, 'Back to kiosk');
    const kioskName = 'Synthetic Kiosk Member';
    await press(tester, 'Register as a member or visitor');
    await waitFor(tester, find.text('Display name'));
    expect(find.text('Passphrase'), findsNothing);
    await enter(tester, 'Display name', kioskName);
    await enter(tester, 'Member or visitor code', 'KIOSK-01');
    await press(tester, 'Visitor');
    await press(tester, 'Member');
    await press(tester, 'I agree to register for church check-in');
    await press(tester, 'Save profile');
    await waitFor(tester, find.text('Registration was saved on this device.'));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text(kioskName), findsNothing);

    await press(tester, 'Ask a volunteer');
    await enter(tester, 'Staff username', 'sampleadmin');
    await enter(tester, 'Passphrase', password);
    await press(tester, 'Unlock');

    await enter(tester, 'Name or person code', 'KIOSK-01');
    await press(tester, 'Continue');
    await press(tester, '$kioskName · KIOSK-01');
    await press(tester, 'Record attendance');
    await waitFor(tester, find.text('Your check-in was saved on this device.'));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text(name), findsNothing);
  });
  testWidgets('bundled Android scanner decodes a synthetic QR offline', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('oneflock-qr-');
      final scanner = MobileScannerController(
        autoStart: false,
        formats: [BarcodeFormat.qrCode],
      );
      try {
        final token = 'of1.${randomSecret()}';
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
        canvas.translate(20, 20);
        QrPainter(
          data: token,
          version: QrVersions.auto,
          gapless: true,
        ).paint(canvas, const ui.Size(300, 300));
        final picture = recorder.endRecording();
        final image = await picture.toImage(340, 340);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        image.dispose();
        picture.dispose();
        final file = await File(paths.join(directory.path, 'synthetic.png'))
            .writeAsBytes(
              bytes.buffer.asUint8List(
                bytes.offsetInBytes,
                bytes.lengthInBytes,
              ),
            );
        final decoded = await scanner.analyzeImage(
          file.path,
          formats: [BarcodeFormat.qrCode],
        );
        expect(decoded?.barcodes.single.rawValue, token);
      } finally {
        await scanner.dispose();
        await directory.delete(recursive: true);
      }
    });
  });
}
