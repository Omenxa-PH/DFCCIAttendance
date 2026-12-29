import 'package:drift/drift.dart';

import '../../storage/local_database.dart';
import '../../storage/local_repositories.dart';
import '../access/local_access.dart';

enum PersonKind { member, visitor }

enum FacePreference { declined, withdrawn }

final class ProfileReviewRequired extends AccessFailure {
  const ProfileReviewRequired(this.matches)
    : super('Review the matching profiles first.');
  final List<({String id, String name, String code})> matches;
}

final class LocalPeople {
  LocalPeople(this.access)
    : _audit = LocalAuditRepository(access.database, access.clock, access.ids);
  final LocalAccess access;
  final AuditRepository _audit;

  LocalDatabase get _db => access.database;
  static const noticeVersion = 'registration-v1';
  static const facePolicyVersion = 'optional-face-v1';

  Expression<bool> _scope(People t, StaffSession session) =>
      t.churchId.equals(session.churchId) & t.campusId.equals(session.campusId);

  static String _normalized(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  // Prompt for exact names and small spelling differences. Staff decide identity.
  static bool _similarName(String left, String right) {
    if (left == right) return true;
    if (left.length < 5 ||
        right.length < 5 ||
        (left.length - right.length).abs() > 1) {
      return false;
    }
    final shorter = left.length <= right.length ? left : right;
    final longer = left.length <= right.length ? right : left;
    var i = 0;
    var j = 0;
    var edits = 0;
    while (i < shorter.length && j < longer.length) {
      if (shorter.codeUnitAt(i) != longer.codeUnitAt(j)) {
        if (++edits > 1) return false;
        if (shorter.length < longer.length) {
          j++;
          continue;
        }
      }
      i++;
      j++;
    }
    return edits + longer.length - j <= 1;
  }

  Future<List<PeopleData>> search(StaffSession session, String query) async {
    await access.require(session);
    final term = _normalized(query);
    final escaped = term
        .replaceAll('!', '!!')
        .replaceAll('%', '!%')
        .replaceAll('_', '!_');
    final rows =
        await (_db.select(_db.people)
              ..where(
                (t) =>
                    _scope(t, session) &
                    (term.isEmpty
                        ? const Constant(true)
                        : t.nameKey.like('%$escaped%', escapeChar: '!') |
                              t.code.equals(term.toUpperCase())),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.nameKey),
                (t) => OrderingTerm.asc(t.code),
              ])
              ..limit(100))
            .get();
    await access.require(session);
    return rows;
  }

  Future<PeopleData> _selected(StaffSession session, String id) async {
    final row = await (_db.select(
      _db.people,
    )..where((t) => _scope(t, session) & t.id.equals(id))).getSingleOrNull();
    if (row == null) throw const AccessFailure('This profile is unavailable.');
    return row;
  }

  Future<PeopleData> save(
    StaffSession session, {
    required String name,
    required String code,
    required PersonKind kind,
    required bool active,
    required String contact,
    required bool agreed,
    PeopleData? previous,
    Set<String> reviewedIds = const {},
  }) => _save(
    churchId: session.churchId,
    campusId: session.campusId,
    actorId: session.id,
    authorize: () async {
      await access.require(session);
    },
    name: name,
    code: code,
    kind: kind,
    active: active,
    contact: contact,
    agreed: agreed,
    previous: previous,
    reviewedIds: reviewedIds,
  );

  Future<void> registerAtKiosk({
    required String churchId,
    required String campusId,
    required String actorId,
    required Future<void> Function() authorize,
    required String name,
    required String code,
    required PersonKind kind,
    required bool agreed,
  }) async {
    await _save(
      churchId: churchId,
      campusId: campusId,
      actorId: actorId,
      authorize: authorize,
      name: name,
      code: code,
      kind: kind,
      active: true,
      contact: '',
      agreed: agreed,
      kiosk: true,
    );
  }

  Future<PeopleData> _save({
    required String churchId,
    required String campusId,
    required String actorId,
    required Future<void> Function() authorize,
    required String name,
    required String code,
    required PersonKind kind,
    required bool active,
    required String contact,
    required bool agreed,
    PeopleData? previous,
    Set<String> reviewedIds = const {},
    bool kiosk = false,
  }) async {
    final display = name.trim();
    final memberCode = code.trim().toUpperCase();
    if (display.isEmpty ||
        display.length > 120 ||
        contact.trim().length > 160) {
      throw const AccessFailure(
        'Enter a name up to 120 characters and optional contact up to 160.',
      );
    }
    if (!RegExp(r'^[A-Z0-9][A-Z0-9-]{1,23}$').hasMatch(memberCode)) {
      throw const AccessFailure(
        'Use 2–24 letters, numbers or dashes for the member code.',
      );
    }
    if (previous == null && !agreed) {
      throw const AccessFailure('Confirm permission to register first.');
    }

    Expression<bool> scope(People table) =>
        table.churchId.equals(churchId) & table.campusId.equals(campusId);
    Future<PeopleData> selectedProfile(String id) => (_db.select(
      _db.people,
    )..where((row) => scope(row) & row.id.equals(id))).getSingle();

    return _db.transaction(() async {
      await authorize();
      final selected = previous == null
          ? null
          : await (_db.select(_db.people)
                  ..where((row) => scope(row) & row.id.equals(previous.id)))
                .getSingleOrNull();
      if (previous != null && selected == null) {
        throw const AccessFailure('This profile is unavailable.');
      }
      if (selected != null && selected.revision != previous!.revision) {
        throw const AccessFailure(
          'This profile changed. Close and reopen it before editing.',
        );
      }
      final codeOwner =
          await (_db.select(_db.people)..where(
                (t) => t.churchId.equals(churchId) & t.code.equals(memberCode),
              ))
              .getSingleOrNull();
      if (codeOwner != null && codeOwner.id != selected?.id) {
        if (kiosk) {
          throw const AccessFailure(
            'Ask a volunteer to complete registration.',
          );
        }
        throw const AccessFailure(
          'That code is already in use. Select the existing profile or choose another code.',
        );
      }
      final nameKey = _normalized(display);
      if (selected == null || selected.nameKey != nameKey) {
        final table = _db.people;
        final candidates =
            await (_db.selectOnly(table)
                  ..addColumns([
                    table.id,
                    table.name,
                    table.nameKey,
                    table.code,
                  ])
                  ..where(scope(table)))
                .get();
        final duplicates = [
          for (final candidate in candidates)
            if (candidate.read(table.id) != selected?.id &&
                _similarName(candidate.read(table.nameKey)!, nameKey))
              (
                id: candidate.read(table.id)!,
                name: candidate.read(table.name)!,
                code: candidate.read(table.code)!,
              ),
        ];
        if (!reviewedIds.containsAll(duplicates.map((row) => row.id))) {
          if (kiosk) {
            throw const AccessFailure(
              'Ask a volunteer to complete registration.',
            );
          }
          throw ProfileReviewRequired(duplicates);
        }
      }
      final id = selected?.id ?? access.ids.next();
      if (selected == null) {
        await _db
            .into(_db.people)
            .insert(
              PeopleCompanion.insert(
                id: id,
                churchId: churchId,
                campusId: campusId,
                code: memberCode,
                name: display,
                nameKey: _normalized(display),
                kind: kind.name,
                contact: Value(contact.trim().isEmpty ? null : contact.trim()),
                registrationNotice: noticeVersion,
                registeredAt: access.clock.now(),
              ),
            );
      } else {
        await (_db.update(
          _db.people,
        )..where((t) => scope(t) & t.id.equals(id))).write(
          PeopleCompanion(
            code: Value(memberCode),
            name: Value(display),
            nameKey: Value(_normalized(display)),
            kind: Value(kind.name),
            active: Value(active),
            contact: Value(contact.trim().isEmpty ? null : contact.trim()),
            revision: Value(selected.revision + 1),
            qrDigest: active ? const Value.absent() : const Value(null),
          ),
        );
      }
      await _audit.record(
        kiosk
            ? 'profile.kiosk_registered'
            : (selected == null ? 'profile.created' : 'profile.updated'),
        churchId: churchId,
        actorId: actorId,
        subjectId: id,
      );
      await authorize();
      return selectedProfile(id);
    });
  }

  Future<String> replaceQr(StaffSession session, String id) =>
      _db.transaction(() async {
        await access.require(session);
        final row = await _selected(session, id);
        if (!row.active) {
          throw const AccessFailure(
            'Reactivate the profile before issuing a QR.',
          );
        }
        final token = 'of1.${randomSecret()}';
        await (_db.update(
          _db.people,
        )..where((t) => _scope(t, session) & t.id.equals(id))).write(
          PeopleCompanion(
            qrDigest: Value(secretDigest(token)),
            revision: Value(row.revision + 1),
          ),
        );
        await _audit.record(
          'profile.qr_replaced',
          churchId: session.churchId,
          actorId: session.id,
          subjectId: id,
        );
        return token;
      });

  Future<PeopleData?> resolveQr(StaffSession session, String token) async {
    await access.require(session);
    final digest = qrDigestForToken(token);
    if (digest == null) return null;
    final result =
        await (_db.select(_db.people)..where(
              (row) =>
                  _scope(row, session) &
                  row.active.equals(true) &
                  row.qrDigest.equals(digest),
            ))
            .getSingleOrNull();
    await access.require(session);
    return result;
  }

  static String? qrDigestForToken(String token) =>
      RegExp(r'^of1\.[A-Za-z0-9_-]{43}$').hasMatch(token)
      ? secretDigest(token)
      : null;

  Future<void> recordFaceChoice(
    StaffSession session,
    String id,
    FacePreference choice,
  ) => _db.transaction(() async {
    await access.require(session);
    await _selected(session, id);
    await _db
        .into(_db.faceChoices)
        .insert(
          FaceChoicesCompanion.insert(
            id: access.ids.next(),
            personId: id,
            actorId: session.id,
            policyVersion: facePolicyVersion,
            decision: choice.name,
            recordedAt: access.clock.now(),
          ),
        );
    await _audit.record(
      'face.${choice.name}',
      churchId: session.churchId,
      actorId: session.id,
      subjectId: id,
    );
  });

  Future<FacePreference?> faceChoice(StaffSession session, String id) async {
    await access.require(session);
    await _selected(session, id);
    final row =
        await (_db.select(_db.faceChoices)
              ..where((t) => t.personId.equals(id))
              ..orderBy([(t) => OrderingTerm.desc(t.rowId)])
              ..limit(1))
            .getSingleOrNull();
    await access.require(session);
    return row == null ? null : FacePreference.values.byName(row.decision);
  }
}
