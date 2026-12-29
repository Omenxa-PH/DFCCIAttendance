import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/device_services.dart';
import '../../storage/local_database.dart';
import '../attendance/attendance_page.dart';
import '../attendance/local_attendance.dart';
import '../attendance/kiosk_page.dart';
import '../people/local_people.dart';
import '../people/people_page.dart';
import '../workspace/workspace.dart';
import 'local_access.dart';

class AccessGate extends StatefulWidget {
  const AccessGate({
    required this.database,
    required this.clock,
    required this.ids,
    required this.theme,
    super.key,
  });
  final LocalDatabase database;
  final Clock clock;
  final IdSource ids;
  final ThemeData theme;

  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> {
  late final LocalAccess _access;
  late Future<({bool configured, String churchName, ServiceKiosk? kiosk})>
  _entry;
  late final LocalAttendance _attendance;
  late final AppLifecycleListener _lifecycle;
  GoRouter? _router;
  Timer? _idleTimer;
  ServiceKiosk? _kiosk;
  bool _kioskSignIn = false;
  KioskStaffTask _kioskTask = KioskStaffTask.exit;
  int _kioskView = 0;
  String? _kioskStatus;

  @override
  void initState() {
    super.initState();
    _access = LocalAccess(
      widget.database,
      widget.clock,
      widget.ids,
      const PasswordVerifier(),
    );
    _attendance = LocalAttendance(_access, LocalPeople(_access));
    _entry = _loadEntry();
    _lifecycle = AppLifecycleListener(
      onHide: _lock,
      onPause: _lock,
      onDetach: _lock,
    );
  }

  Future<({bool configured, String churchName, ServiceKiosk? kiosk})>
  _loadEntry() async {
    final entry = await _attendance.publicEntry();
    if (mounted && _router == null && _kiosk == null && entry.kiosk != null) {
      setState(() => _kiosk = entry.kiosk);
    } else {
      entry.kiosk?.close();
    }
    return entry;
  }

  void _activity() {
    if (_router == null) return;
    _access.noteActivity();
    _idleTimer?.cancel();
    _idleTimer = Timer(LocalAccess.idleLimit, _lock);
  }

  void _lock({bool restore = true}) {
    _access.lock();
    _idleTimer?.cancel();
    final old = _router;
    if (!mounted) return;
    final kiosk = _kiosk;
    if (kiosk != null) {
      kiosk.reset();
      setState(() {
        _kioskView++;
        _kioskStatus = null;
        _kioskSignIn = false;
      });
    }
    if (old == null) {
      if (kiosk == null && _kioskSignIn) setState(() => _kioskSignIn = false);
      return;
    }
    setState(() {
      _router = null;
      _kioskSignIn = false;
      if (restore && _kiosk == null) _entry = _loadEntry();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _startKiosk(ServiceKiosk kiosk, String? status) {
    _lock(restore: false);
    setState(() {
      _kiosk = kiosk;
      _kioskStatus = status;
    });
  }

  void _open(StaffSession session) {
    var handoffServiceId = _kioskTask == KioskStaffTask.exit
        ? null
        : _kiosk?.service.id;
    final people = LocalPeople(_access);
    final attendance = _attendance;
    final router = GoRouter(
      routes: [
        for (final destination in WorkspaceDestination.values)
          GoRoute(
            path: destination.path,
            builder: (context, state) {
              final handoff = destination == WorkspaceDestination.today
                  ? handoffServiceId
                  : null;
              if (handoff != null) handoffServiceId = null;
              return Workspace(
                destination: destination,
                onLock: _lock,
                content: switch (destination) {
                  WorkspaceDestination.today ||
                  WorkspaceDestination.services => AttendancePage(
                    attendance: attendance,
                    session: session,
                    manage: destination == WorkspaceDestination.services,
                    kioskServiceId: handoff,
                    onOpenKiosk: _startKiosk,
                  ),
                  WorkspaceDestination.people => PeoplePage(
                    people: people,
                    session: session,
                  ),
                  WorkspaceDestination.device
                      when session.role == StaffRole.administrator =>
                    StaffTools(access: _access, session: session),
                  _ => null,
                },
              );
            },
          ),
      ],
    );
    _kiosk?.close();
    setState(() {
      _kiosk = null;
      _kioskSignIn = false;
      _kioskTask = KioskStaffTask.exit;
      _router = router;
    });
    _activity();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _idleTimer?.cancel();
    _access.lock();
    _router?.dispose();
    _kiosk?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    if (router != null) {
      return MaterialApp.router(
        key: const ValueKey('staff'),
        title: 'DFCCI Attendance',
        theme: widget.theme,
        routerConfig: router,
        builder: (context, child) => Listener(
          onPointerDown: (_) => _activity(),
          child: Focus(
            canRequestFocus: false,
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) _activity();
              return KeyEventResult.ignored;
            },
            child: child!,
          ),
        ),
      );
    }
    final kiosk = _kiosk;
    if (kiosk != null) {
      return MaterialApp(
        key: ValueKey((_kioskView, _kioskSignIn)),
        title: 'DFCCI Attendance',
        theme: widget.theme,
        home: _kioskSignIn
            ? AccessForm(
                access: _access,
                isConfigured: true,
                onUnlocked: _open,
                onConfigured: () {},
                allowRecovery: false,
                onCancel: () => setState(() => _kioskSignIn = false),
              )
            : KioskPage(
                kiosk: kiosk,
                initialStatus: _kioskStatus,
                clock: widget.clock,
                onStaffSignIn: (task) {
                  kiosk.reset();
                  setState(() {
                    _kioskStatus = null;
                    _kioskTask = task;
                    _kioskSignIn = true;
                  });
                },
              ),
      );
    }
    return MaterialApp(
      key: ValueKey(('locked', _kioskSignIn)),
      title: 'DFCCI Attendance',
      theme: widget.theme,
      home: FutureBuilder(
        future: _entry,
        builder: (context, state) {
          if (state.hasError) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => setState(() {
                    _entry = _loadEntry();
                  }),
                  child: const Text('Retry local setup check'),
                ),
              ),
            );
          }
          if (!state.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final entry = state.data!;
          if (entry.configured && !_kioskSignIn) {
            return PublicKioskStandby(
              churchName: entry.churchName,
              onSignIn: () => setState(() => _kioskSignIn = true),
            );
          }
          return AccessForm(
            access: _access,
            isConfigured: entry.configured,
            onUnlocked: _open,
            onConfigured: () => setState(() => _entry = _loadEntry()),
            onCancel: entry.configured
                ? () => setState(() => _kioskSignIn = false)
                : null,
          );
        },
      ),
    );
  }
}

class AccessForm extends StatefulWidget {
  const AccessForm({
    required this.access,
    required this.isConfigured,
    required this.onUnlocked,
    required this.onConfigured,
    this.onCancel,
    this.allowRecovery = true,
    super.key,
  });
  final LocalAccess access;
  final bool isConfigured;
  final ValueChanged<StaffSession> onUnlocked;
  final VoidCallback onConfigured;
  final VoidCallback? onCancel;
  final bool allowRecovery;

  @override
  State<AccessForm> createState() => _AccessFormState();
}

class _AccessFormState extends State<AccessForm> {
  final _church = TextEditingController();
  final _campus = TextEditingController();
  final _zone = TextEditingController(text: 'Asia/Manila');
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _oldKey = TextEditingController();
  bool _recover = false;
  bool _busy = false;
  String? _error;
  bool get _setup => !widget.isConfigured;

  @override
  void dispose() {
    for (final controller in [
      _church,
      _campus,
      _zone,
      _username,
      _password,
      _confirm,
      _oldKey,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<String?> _prepareRecovery() async {
    final secret = randomSecret();
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          _recover
              ? 'Save the replacement recovery key'
              : 'Save your recovery key',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Keep this key in your church’s approved secure storage. It resets the administrator on this device. It will only be shown here.',
              ),
              const SizedBox(height: 16),
              SelectableText(
                secret,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('I saved the key'),
          ),
        ],
      ),
    );
    return accepted == true ? secret : null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_setup || _recover) {
        if (_password.text != _confirm.text) {
          throw const AccessFailure('The passphrases do not match.');
        }
        final key = await _prepareRecovery();
        if (key == null || !mounted) return;
        if (_setup) {
          await widget.access.setup(
            churchName: _church.text,
            campusName: _campus.text,
            zone: _zone.text.trim(),
            username: _username.text,
            password: _password.text,
            recovery: key,
          );
          if (mounted) widget.onConfigured();
        } else {
          await widget.access.recover(_oldKey.text.trim(), _password.text, key);
          if (mounted) setState(() => _recover = false);
        }
      } else {
        final session = await widget.access.unlock(
          _username.text,
          _password.text,
        );
        if (mounted) widget.onUnlocked(session);
      }
    } catch (error) {
      if (mounted) setState(() => _error = accessMessage(error));
    } finally {
      if (mounted) {
        _password.clear();
        _confirm.clear();
        _oldKey.clear();
        setState(() => _busy = false);
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool secret = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      controller: controller,
      enabled: !_busy,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      obscureText: secret,
      autocorrect: !secret,
      enableSuggestions: !secret,
      textInputAction: TextInputAction.next,
      maxLength: 256,
      buildCounter: (
        _, {
        required currentLength,
        required isFocused,
        maxLength,
      }) => null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final title = _setup
        ? 'Set up this device'
        : _recover
        ? 'Recover administrator access'
        : 'Staff sign-in';
    return Scaffold(
      appBar: AppBar(
        title: const OneFlockBrand(),
        backgroundColor: const Color(0xfff5f1e8),
        shape: const Border(bottom: BorderSide(color: Color(0xffddd5c4))),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 40,
                      fontFamily: 'Instrument Serif',
                    ),
                  ),
                ),
                Text(
                  _setup
                      ? 'Set up one church and campus. This works offline.'
                      : 'Sign in with your individual staff account.',
                ),
                const SizedBox(height: 24),
                if (_setup) ...[
                  _field(_church, 'Church name'),
                  _field(_campus, 'Campus name'),
                  _field(_zone, 'Time zone'),
                ],
                if (!_recover) _field(_username, 'Staff username'),
                if (_recover)
                  _field(_oldKey, 'Device recovery key', secret: true),
                _field(
                  _password,
                  _setup || _recover
                      ? 'Administrator passphrase'
                      : 'Passphrase',
                  secret: true,
                ),
                if (_setup || _recover) ...[
                  const Text('Use at least 8 characters.'),
                  _field(_confirm, 'Confirm passphrase', secret: true),
                ],
                if (_error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(
                    _busy
                        ? 'Please wait…'
                        : _setup
                        ? 'Set up offline'
                        : _recover
                        ? 'Replace passphrase'
                        : 'Unlock',
                  ),
                ),
                if (widget.onCancel != null)
                  TextButton(
                    onPressed: _busy ? null : widget.onCancel,
                    child: const Text('Back to kiosk'),
                  ),
                if (!_setup && widget.allowRecovery)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _recover = !_recover;
                            _error = null;
                            _password.clear();
                            _confirm.clear();
                            _oldKey.clear();
                          }),
                    child: Text(
                      _recover
                          ? 'Back to staff sign-in'
                          : 'Recover administrator access',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StaffTools extends StatefulWidget {
  const StaffTools({required this.access, required this.session, super.key});
  final LocalAccess access;
  final StaffSession session;

  @override
  State<StaffTools> createState() => _StaffToolsState();
}

class _StaffToolsState extends State<StaffTools> {
  late var _accounts = widget.access.registrars(widget.session);
  String? _error;

  Future<void> _add() async {
    final values = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _RegistrarForm(),
    );
    if (values == null || !mounted) return;
    await _act(
      () => widget.access.createRegistrar(widget.session, values.$1, values.$2),
    );
  }

  Future<void> _act(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) {
        setState(() {
          _accounts = widget.access.registrars(widget.session);
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = accessMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Encrypted storage ready. Face check-in is off.'),
      const SizedBox(height: 24),
      Text('Registrars', style: Theme.of(context).textTheme.titleLarge),
      OutlinedButton(onPressed: _add, child: const Text('Add registrar')),
      if (_error != null) Semantics(liveRegion: true, child: Text(_error!)),
      FutureBuilder(
        future: _accounts,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('Staff accounts are unavailable.');
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          return Column(
            children: [
              if (snapshot.data!.isEmpty) const Text('No registrars added.'),
              for (final account in snapshot.data!)
                ListTile(
                  title: Text(account.username),
                  subtitle: Text(
                    account.active ? 'Registrar' : 'Access revoked',
                  ),
                  trailing: account.active
                      ? TextButton(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Revoke staff access?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Keep access'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Revoke'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && mounted) {
                              await _act(
                                () => widget.access.revokeRegistrar(
                                  widget.session,
                                  account.id,
                                ),
                              );
                            }
                          },
                          child: const Text('Revoke'),
                        )
                      : null,
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _RegistrarForm extends StatefulWidget {
  const _RegistrarForm();
  @override
  State<_RegistrarForm> createState() => _RegistrarFormState();
}

class _RegistrarFormState extends State<_RegistrarForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add a registrar'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _username,
            decoration: const InputDecoration(labelText: 'Staff username'),
          ),
          TextField(
            controller: _password,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 256,
            decoration: const InputDecoration(
              labelText: 'Passphrase (at least 8 characters)',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () =>
            Navigator.pop(context, (_username.text, _password.text)),
        child: const Text('Add registrar'),
      ),
    ],
  );
}
