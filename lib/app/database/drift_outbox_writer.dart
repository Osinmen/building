import 'dart:convert';

import '../../core/sync/outbox/outbox_writer.dart';
import '../../kernel/ids/entity_id.dart';
import '../../kernel/time/clock.dart';
import 'app_database.dart';

final class DriftOutboxWriter implements OutboxWriter {
  const DriftOutboxWriter(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<void> enqueue(OutboxMessage message) async {
    await _db.into(_db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            id: EntityId.generate(now: _clock.now()).value,
            entityType: message.entityType,
            entityId: message.entityId.value,
            operation: message.operation.name,
            payload: jsonEncode(message.payload),
            createdAt: _clock.now(),
          ),
        );
  }
}
