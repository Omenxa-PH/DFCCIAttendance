import 'package:drift/drift.dart';

import '../foundation/device_services.dart';
import 'local_database.dart';

abstract interface class AuditRepository {
  Future<void> record(
    String action, {
    String? churchId,
    String? actorId,
    String? subjectId,
  });
}

abstract interface class OutboxRepository {
  Future<void> enqueue({
    required String churchId,
    required String operationId,
    required String operationKind,
    required String payload,
  });
}

final class LocalAuditRepository implements AuditRepository {
  LocalAuditRepository(this.database, this.clock, this.ids);

  final LocalDatabase database;
  final Clock clock;
  final IdSource ids;

  @override
  Future<void> record(
    String action, {
    String? churchId,
    String? actorId,
    String? subjectId,
  }) async {
    await database
        .into(database.auditEntries)
        .insert(
          AuditEntriesCompanion.insert(
            id: ids.next(),
            action: action,
            churchId: Value(churchId),
            actorId: Value(actorId),
            subjectId: Value(subjectId),
            recordedAt: clock.now(),
          ),
        );
  }
}

final class LocalOutboxRepository implements OutboxRepository {
  LocalOutboxRepository(this.database, this.clock);

  final LocalDatabase database;
  final Clock clock;

  @override
  Future<void> enqueue({
    required String churchId,
    required String operationId,
    required String operationKind,
    required String payload,
  }) async {
    await database
        .into(database.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            churchId: churchId,
            operationId: operationId,
            operationKind: operationKind,
            payload: payload,
            queuedAt: clock.now(),
          ),
        );
  }
}
