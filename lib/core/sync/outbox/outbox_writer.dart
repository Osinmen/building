import '../../../kernel/ids/entity_id.dart';

enum OutboxOperation { insert, update, delete }

/// One change to be synced.
final class OutboxMessage {
  const OutboxMessage({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
  });

  final String entityType;
  final EntityId entityId;
  final OutboxOperation operation;

  /// Plain JSON-friendly map (strings, ints, bools, nulls, lists, maps).
  /// Money as minor-unit ints and quantities as thousandths: never doubles.
  final Map<String, Object?> payload;
}

/// Queues changes for sync. Call it from repositories INSIDE the same
/// TransactionRunner.run as the data write. The Drift implementation lives
/// in app/database/drift_outbox_writer.dart.
abstract interface class OutboxWriter {
  Future<void> enqueue(OutboxMessage message);
}
