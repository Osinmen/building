import 'package:drift/drift.dart';

/// Queue of local changes waiting to be sent to the server. A row is added
/// in the SAME transaction as the data change it describes, so a change can
/// never be saved without being queued (or the other way round).
class OutboxEntries extends Table {
  @override
  String get tableName => 'sync_outbox';

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();

  /// e.g. 'product', 'sale_invoice'.
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();

  /// 'insert' | 'update' | 'delete' (see OutboxOperation).
  TextColumn get operation => text()();

  /// JSON snapshot of the row at the time of the change.
  TextColumn get payload => text()();

  DateTimeColumn get createdAt => dateTime()();

  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  /// Null until the server confirmed receipt.
  DateTimeColumn get sentAt => dateTime().nullable()();
}
