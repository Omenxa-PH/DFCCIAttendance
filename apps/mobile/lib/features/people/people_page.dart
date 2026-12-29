import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../storage/local_database.dart';
import '../access/local_access.dart';
import '../face/private_face_rehearsal.dart';
import 'local_people.dart';

class PeoplePage extends StatefulWidget {
  const PeoplePage({required this.people, required this.session, super.key});
  final LocalPeople people;
  final StaffSession session;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _query = TextEditingController();
  late Future<List<PeopleData>> _results;
  String? _message;

  @override
  void initState() {
    super.initState();
    _results = widget.people.search(widget.session, '');
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {
    _results = widget.people.search(widget.session, _query.text);
  });

  Future<void> _edit([PeopleData? row]) async {
    final saved = await showDialog<PeopleData>(
      context: context,
      builder: (_) => _ProfileForm(
        people: widget.people,
        session: widget.session,
        row: row,
      ),
    );
    if (saved != null && mounted) {
      setState(
        () =>
            _message = row == null ? 'Profile registered.' : 'Profile updated.',
      );
      _refresh();
    }
  }

  Future<void> _lookupQr() async {
    final token = await showDialog<String>(
      context: context,
      builder: (_) => const MembershipQrScanner(),
    );
    if (!mounted || token == null) return;
    try {
      final row = await widget.people.resolveQr(widget.session, token);
      if (!mounted) return;
      if (row == null) {
        setState(
          () => _message =
              'No active profile matches that QR. Search by name or code.',
        );
      } else {
        await _showProfile(row);
      }
    } catch (error) {
      if (mounted) setState(() => _message = accessMessage(error));
    }
  }

  Future<void> _showProfile(PeopleData row) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(row.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${row.code} · ${row.kind == 'member' ? 'Member' : 'Visitor'} · ${row.active ? 'Active' : 'Inactive'}',
              ),
              if (row.contact != null) Text(row.contact!),
              const SizedBox(height: 12),
              const Text(
                'Profile lookup only. Attendance is recorded from a worship service.',
              ),
              const SizedBox(height: 12),
              FutureBuilder(
                future: widget.people.faceChoice(widget.session, row.id),
                builder: (context, state) => Text(
                  'Face check-in is off${switch (state.data) {
                    FacePreference.declined => ' · Declined',
                    FacePreference.withdrawn => ' · Withdrawal recorded',
                    null => '',
                  }}',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'face'),
            child: const Text('Face preferences'),
          ),
          if (privateFaceRehearsalAvailable)
            const PrivateFaceRehearsalButton()
          else
            const TextButton(
              onPressed: null,
              child: Text('Face enrollment unavailable'),
            ),
          if (row.active)
            TextButton(
              onPressed: () => Navigator.pop(context, 'qr'),
              child: const Text('Issue or replace QR'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'edit'),
            child: const Text('Edit profile'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    try {
      switch (action) {
        case 'edit':
          await _edit(row);
        case 'qr':
          await _issueQr(row);
        case 'face':
          await _faceChoice(row);
      }
    } catch (error) {
      if (mounted) setState(() => _message = accessMessage(error));
    }
  }

  Future<void> _issueQr(PeopleData row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Issue or replace a QR?'),
        content: const Text(
          'Confirm the person’s identity privately. Any previous QR will stop working.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Issue QR'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final token = await widget.people.replaceQr(widget.session, row.id);
    if (!mounted) return;
    _refresh();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Member QR'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Show this only to the person. The previous QR no longer works.',
              ),
              const SizedBox(height: 12),
              SizedBox.square(
                dimension: 190,
                child: QrImageView(
                  data: token,
                  size: 190,
                  backgroundColor: Colors.white,
                  semanticsLabel: 'Private profile lookup QR',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _faceChoice(PeopleData row) async {
    final choice = await showDialog<FacePreference>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record a face preference'),
        content: const Text(
          'Ask the person privately. Attendance is voluntary. QR and staff lookup are available without face check-in. Confirm a withdrawal request before recording it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, FacePreference.declined),
            child: const Text('Record decline'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, FacePreference.withdrawn),
            child: const Text('Record withdrawal'),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    await widget.people.recordFaceChoice(widget.session, row.id, choice);
    if (mounted) setState(() => _message = 'Face preference recorded.');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Find a person privately by name, member code or QR.'),
      const SizedBox(height: 12),
      TextField(
        controller: _query,
        onChanged: (_) => _refresh(),
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'Search name or member code',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.person_add_alt),
            label: const Text('Register a person'),
          ),
          OutlinedButton.icon(
            onPressed: _lookupQr,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan QR to look up'),
          ),
        ],
      ),
      if (_message != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(liveRegion: true, child: Text(_message!)),
        ),
      const SizedBox(height: 16),
      FutureBuilder(
        future: _results,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) return Text(accessMessage(snapshot.error!));
          final rows = snapshot.data!;
          if (rows.isEmpty) return const Text('No matching profiles.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                ListTile(
                  title: Text(row.name),
                  subtitle: Text(
                    '${row.code} · ${row.kind == 'member' ? 'Member' : 'Visitor'}${row.active ? '' : ' · Inactive'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showProfile(row),
                ),
              if (rows.length == 100)
                const Text(
                  'Showing the first 100 matches. Narrow your search.',
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.people, required this.session, this.row});
  final LocalPeople people;
  final StaffSession session;
  final PeopleData? row;
  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final _name = TextEditingController(text: widget.row?.name);
  late final _code = TextEditingController(text: widget.row?.code);
  late final _contact = TextEditingController(text: widget.row?.contact);
  late var _kind = PersonKind.values.byName(widget.row?.kind ?? 'visitor');
  late var _active = widget.row?.active ?? true;
  bool _agreed = false;
  bool _busy = false;
  List<({String id, String name, String code})> _candidates = [];
  Set<String> _reviewIds = {};
  bool _different = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _resetReview(String _) {
    if (_reviewIds.isEmpty) return;
    setState(() {
      _reviewIds = {};
      _candidates = [];
      _different = false;
      _error = null;
    });
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await widget.people.save(
        widget.session,
        name: _name.text,
        code: _code.text,
        contact: _contact.text,
        kind: _kind,
        active: _active,
        agreed: _agreed,
        previous: widget.row,
        reviewedIds: _different ? _reviewIds : const {},
      );
      if (mounted) Navigator.pop(context, saved);
    } on ProfileReviewRequired catch (error) {
      if (mounted) {
        setState(() {
          _reviewIds = error.matches.map((row) => row.id).toSet();
          _candidates = error.matches;
          _error = error.message;
          _different = false;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = accessMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 540),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                widget.row == null ? 'Register a person' : 'Edit profile',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.row == null)
                      const Text(
                        'Explain why you are collecting this information. A person can attend without registering.',
                      ),
                    TextField(
                      controller: _name,
                      enabled: !_busy,
                      maxLength: 120,
                      onChanged: _resetReview,
                      decoration: const InputDecoration(
                        labelText: 'Display name',
                      ),
                    ),
                    TextField(
                      controller: _code,
                      enabled: !_busy,
                      maxLength: 24,
                      onChanged: _resetReview,
                      decoration: const InputDecoration(
                        labelText: 'Member or visitor code',
                      ),
                    ),
                    DropdownButtonFormField<PersonKind>(
                      initialValue: _kind,
                      decoration: const InputDecoration(
                        labelText: 'Profile type',
                      ),
                      items: [
                        for (final kind in PersonKind.values)
                          DropdownMenuItem(
                            value: kind,
                            child: Text(
                              kind == PersonKind.member ? 'Member' : 'Visitor',
                            ),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _kind = value!),
                    ),
                    TextField(
                      controller: _contact,
                      enabled: !_busy,
                      maxLength: 160,
                      decoration: const InputDecoration(
                        labelText: 'Contact (optional)',
                      ),
                    ),
                    if (widget.row == null)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('The person agreed to register'),
                        value: _agreed,
                        onChanged: _busy
                            ? null
                            : (value) =>
                                  setState(() => _agreed = value ?? false),
                      )
                    else
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active profile'),
                        subtitle: const Text(
                          'Deactivating also disables its QR.',
                        ),
                        value: _active,
                        onChanged: _busy
                            ? null
                            : (value) => setState(() => _active = value),
                      ),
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
                    if (_reviewIds.isNotEmpty) ...[
                      for (final row in _candidates)
                        Text('${row.name} · ${row.code}'),
                      if (_candidates.length == _reviewIds.length)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'I reviewed the matches. This is a different person.',
                          ),
                          value: _different,
                          onChanged: _busy
                              ? null
                              : (value) =>
                                    setState(() => _different = value ?? false),
                        )
                      else
                        const Text(
                          'Close and search for the existing accounts to review them.',
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? 'Saving…' : 'Save profile'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class MembershipQrScanner extends StatefulWidget {
  const MembershipQrScanner({super.key});
  @override
  State<MembershipQrScanner> createState() => _ScannerState();
}

class _ScannerState extends State<MembershipQrScanner> {
  final _controller = MobileScannerController(
    formats: [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Scan a membership QR'),
    content: SizedBox(
      width: 360,
      height: 260,
      child: MobileScanner(
        controller: _controller,
        errorBuilder: (_, error) => const Center(
          child: Text(
            'The camera is unavailable. Close the scanner and search by name or code.',
          ),
        ),
        onDetect: (capture) {
          if (_done || !mounted) return;
          final values = capture.barcodes
              .map((code) => code.rawValue)
              .whereType<String>()
              .toSet();
          if (values.length != 1) return;
          _done = true;
          Navigator.pop(context, values.single);
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close and search manually'),
      ),
    ],
  );
}
