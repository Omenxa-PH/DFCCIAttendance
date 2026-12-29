import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../foundation/device_services.dart';
import '../people/people_page.dart';
import '../people/local_people.dart';
import '../access/local_access.dart';
import '../workspace/design_components.dart';
import '../workspace/workspace.dart';
import 'local_attendance.dart';

enum KioskStaffTask { exit, checkIn }

class KioskPage extends StatefulWidget {
  const KioskPage({
    super.key,
    required this.kiosk,
    required this.clock,
    required this.onStaffSignIn,
    this.initialStatus,
  });

  final ServiceKiosk kiosk;
  final Clock clock;
  final ValueChanged<KioskStaffTask> onStaffSignIn;
  final String? initialStatus;

  @override
  State<KioskPage> createState() => _KioskPageState();
}

class _KioskPageState extends State<KioskPage> {
  late final Timer _clock;
  Timer? _clearStatus;
  bool _busy = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus ?? '';
    if (_status.isNotEmpty) _startStatusTimeout();
    _clock = Timer.periodic(const Duration(seconds: 5), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    _clearStatus?.cancel();
    super.dispose();
  }

  Future<T?> _prompt<T>(WidgetBuilder builder) async {
    final navigator = Navigator.of(context);
    final route = DialogRoute<T>(context: context, builder: builder);
    final timer = Timer(const Duration(seconds: 45), () {
      if (route.isActive) navigator.removeRoute(route);
    });
    try {
      return await navigator.push(route);
    } finally {
      timer.cancel();
    }
  }

  Future<bool> _confirm(String title, String message, String action) async =>
      await _prompt<bool>(
        (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _scan() async {
    if (_busy) return;
    _clearStatus?.cancel();
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      if (!await _confirm(
            'Scan QR code',
            'The camera reads your membership card. You can also ask a volunteer to check in by name.',
            'Open QR scanner',
          ) ||
          !mounted) {
        return;
      }
      final token = await _prompt<String>((_) => const MembershipQrScanner());
      if (!mounted || token == null) return;
      if (!await _confirm(
            'Confirm check-in',
            'Check in for ${widget.kiosk.service.name}?',
            'Check in',
          ) ||
          !mounted) {
        return;
      }
      final outcome = await widget.kiosk.confirmQr(token);
      _showStatus(switch (outcome) {
        CheckInOutcome.recorded => 'Your check-in was saved on this device.',
        CheckInOutcome.alreadyRecorded =>
          'You’re already checked in for this service.',
      });
    } catch (_) {
      _showStatus(
        'We couldn’t complete this check-in. Ask a volunteer for help.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _register() async {
    if (_busy) return;
    _clearStatus?.cancel();
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      final saved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _KioskRegistration(kiosk: widget.kiosk),
      );
      if (saved == true) _showStatus('Registration was saved on this device.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showStatus(String message) {
    if (!mounted) return;
    setState(() => _status = message);
    _startStatusTimeout();
  }

  void _startStatusTimeout() {
    _clearStatus = Timer(
      const Duration(seconds: 12),
      () => setState(() => _status = ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.kiosk.service;
    final local = tz.TZDateTime.from(
      service.startsAt,
      tz.getLocation(service.zone),
    );
    final format = MaterialLocalizations.of(context);
    final date = format.formatFullDate(local);
    final time = format.formatTimeOfDay(TimeOfDay.fromDateTime(local));
    final block = service.checkInBlock(widget.clock.now());
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const OneFlockBrand(),
          backgroundColor: const Color(0xfff5f1e8),
          shape: const Border(bottom: BorderSide(color: Color(0xffddd5c4))),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1104),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ServiceWelcome(
                      serviceName: service.name,
                      churchName: widget.kiosk.churchName,
                      serviceTime: '$date · $time',
                      campusName: widget.kiosk.campusName,
                      onQr: _busy || block != null ? null : _scan,
                      onVolunteer: _busy
                          ? null
                          : () => widget.onStaffSignIn(KioskStaffTask.checkIn),
                      registrationAction: OutlinedButton.icon(
                        onPressed: _busy || block != null ? null : _register,
                        icon: const Icon(Icons.person_add_alt),
                        label: const Text('Register as a member or visitor'),
                      ),
                    ),
                    if (block != null) ...[
                      const SizedBox(height: 12),
                      Text(block),
                    ],
                    if (_status.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Semantics(liveRegion: true, child: Text(_status)),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () {
                            _clearStatus?.cancel();
                            setState(() => _status = '');
                          },
                          child: const Text('Done'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _busy
                            ? null
                            : () => widget.onStaffSignIn(KioskStaffTask.exit),
                        icon: const Icon(Icons.lock_outline),
                        label: const Text('Staff sign-in'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KioskRegistration extends StatefulWidget {
  const _KioskRegistration({required this.kiosk});

  final ServiceKiosk kiosk;

  @override
  State<_KioskRegistration> createState() => _KioskRegistrationState();
}

class _KioskRegistrationState extends State<_KioskRegistration> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  PersonKind _kind = PersonKind.visitor;
  bool _agreed = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_agreed) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.kiosk.register(
        name: _name.text,
        code: _code.text,
        kind: _kind,
        agreed: _agreed,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = accessMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Register a person'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Create a member or visitor profile for church check-in.'),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            enabled: !_saving,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Display name'),
          ),
          TextField(
            controller: _code,
            enabled: !_saving,
            maxLength: 24,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Member or visitor code',
            ),
          ),
          DropdownButtonFormField<PersonKind>(
            initialValue: _kind,
            decoration: const InputDecoration(labelText: 'Profile type'),
            onChanged: _saving
                ? null
                : (value) =>
                      setState(() => _kind = value ?? PersonKind.visitor),
            items: [
              for (final kind in PersonKind.values)
                DropdownMenuItem(
                  value: kind,
                  child: Text(kind == PersonKind.member ? 'Member' : 'Visitor'),
                ),
            ],
          ),
          CheckboxListTile(
            value: _agreed,
            onChanged: _saving
                ? null
                : (value) => setState(() => _agreed = value ?? false),
            title: const Text('I agree to register for church check-in'),
            contentPadding: EdgeInsets.zero,
          ),
          if (_saving)
            const LinearProgressIndicator(
              semanticsLabel: 'Saving registration',
            ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving || !_agreed ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save profile'),
        ),
      ],
    ),
  );
}

class PublicKioskStandby extends StatelessWidget {
  const PublicKioskStandby({
    super.key,
    required this.churchName,
    required this.onSignIn,
  });

  final String churchName;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const OneFlockBrand()),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              DesignSectionHeading('Welcome to $churchName'),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/design/welcome-scene.png',
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'No service is open for kiosk check-in. Ask a volunteer for help.',
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onSignIn,
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Staff sign-in'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
