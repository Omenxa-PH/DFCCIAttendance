import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _requested = bool.fromEnvironment('ONEFLOCK_PRIVATE_REHEARSAL');
const _channel = MethodChannel('com.omnexa.oneflock/private_rehearsal');

bool get privateFaceRehearsalAvailable =>
    _requested && kDebugMode && defaultTargetPlatform == TargetPlatform.android;

class PrivateFaceRehearsalButton extends StatelessWidget {
  const PrivateFaceRehearsalButton({super.key, this.enabled = true});

  final bool enabled;

  Future<void> _open(BuildContext context) async {
    bool opened;
    try {
      opened = await _channel.invokeMethod<bool>('open') ?? false;
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Private face rehearsal is unavailable.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: enabled ? () => _open(context) : null,
    child: const Text('Open private face evaluation'),
  );
}
