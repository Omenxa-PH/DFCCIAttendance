import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as paths;
import 'package:path_provider/path_provider.dart';

import 'local_database.dart';

abstract interface class StorageKeyStore {
  Future<String?> read();
  Future<void> write(String key);
}

final class AndroidStorageKeyStore implements StorageKeyStore {
  static const _slot = 'oneflock.local-database.v1';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  @override
  Future<String?> read() => _storage.read(key: _slot);

  @override
  Future<void> write(String key) => _storage.write(key: _slot, value: key);
}

Future<LocalDatabase> openDeviceStorage() async {
  if (!Platform.isAndroid) {
    throw UnsupportedError('Device storage is qualified for Android only.');
  }
  final directory = await getApplicationSupportDirectory();
  return openProtectedStorage(
    File(paths.join(directory.path, 'oneflock.sqlite')),
    AndroidStorageKeyStore(),
  );
}

/// Called once per application instance before any database use.
Future<LocalDatabase> openProtectedStorage(
  File file,
  StorageKeyStore keyStore,
) async {
  var key = await keyStore.read();
  if (key == null) {
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      if (await File(file.path + suffix).exists()) {
        throw StateError('Existing database has no available key.');
      }
    }
    final random = Random.secure();
    key = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await keyStore.write(key);
    if (await keyStore.read() != key) {
      throw StateError('Device storage key could not be saved.');
    }
  }

  final database = LocalDatabase.encrypted(file, key);
  try {
    await database.verifyOpen();
    return database;
  } catch (_) {
    await database.close();
    rethrow;
  }
}
