import 'dart:math';

abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  @override
  DateTime now() => DateTime.now().toUtc();
}

abstract interface class IdSource {
  String next();
}

final class RandomIdSource implements IdSource {
  final _random = Random.secure();

  @override
  String next() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

enum VerificationAvailability { disabled }

/// The first build exposes capability only. Capture requires a later phase.
abstract interface class CameraCapability {
  bool get available;
}

abstract interface class VerificationEngine {
  VerificationAvailability get availability;
}

final class DisabledCamera implements CameraCapability {
  const DisabledCamera();

  @override
  bool get available => false;
}

final class DisabledVerification implements VerificationEngine {
  const DisabledVerification();

  @override
  VerificationAvailability get availability =>
      VerificationAvailability.disabled;
}
