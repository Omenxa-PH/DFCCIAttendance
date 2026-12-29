import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:timezone/data/latest.dart' as time_zones;

import 'features/access/access_gate.dart';
import 'foundation/device_services.dart';
import 'storage/local_database.dart';
import 'storage/local_repositories.dart';
import 'storage/storage_bootstrap.dart';

final databaseProvider = FutureProvider<LocalDatabase>((ref) async {
  final database = await openDeviceStorage();
  if (!ref.mounted) {
    await database.close();
    throw StateError('Storage is no longer in use.');
  }
  ref.onDispose(database.close);
  return database;
});

final clockProvider = Provider<Clock>((ref) => SystemClock());
final idSourceProvider = Provider<IdSource>((ref) => RandomIdSource());
final cameraProvider = Provider<CameraCapability>(
  (ref) => const DisabledCamera(),
);
final verificationProvider = Provider<VerificationEngine>(
  (ref) => const DisabledVerification(),
);

final auditRepositoryProvider = FutureProvider<AuditRepository>((ref) async {
  final clock = ref.watch(clockProvider);
  final ids = ref.watch(idSourceProvider);
  final database = await ref.watch(databaseProvider.future);
  return LocalAuditRepository(database, clock, ids);
});

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  time_zones.initializeTimeZones();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Bricolage Grotesque',
      'Instrument Serif',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(const ProviderScope(child: OneFlockApp()));
}

class OneFlockApp extends ConsumerWidget {
  const OneFlockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(databaseProvider);
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff0b4892),
        primary: const Color(0xff0b4892),
        surface: const Color(0xfff5f1e8),
        onSurface: const Color(0xff0e1a33),
      ),
      fontFamily: 'Bricolage Grotesque',
      visualDensity: VisualDensity.standard,
      splashColor: const Color(0x280b4892),
      highlightColor: const Color(0x180b4892),
      focusColor: const Color(0x400b4892),
      hoverColor: const Color(0x180b4892),
      scaffoldBackgroundColor: const Color(0xfff5f1e8),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: Color(0xff757d92)),
          foregroundColor: const Color(0xff0b4892),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 56),
          backgroundColor: const Color(0xff06142e),
        ),
      ),
    );
    return storage.when(
      loading: () => MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Opening local storage',
            ),
          ),
        ),
      ),
      error: (_, _) => MaterialApp(
        theme: theme,
        home: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Local storage unavailable',
                  style: TextStyle(fontSize: 26),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Keep the local files intact. Try opening storage again or contact your administrator.',
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => ref.invalidate(databaseProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (database) => AccessGate(
        database: database,
        clock: ref.watch(clockProvider),
        ids: ref.watch(idSourceProvider),
        theme: theme,
      ),
    );
  }
}
