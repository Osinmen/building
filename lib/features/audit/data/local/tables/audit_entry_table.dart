import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Who did what, when. Append-only.
@TableIndex(name: 'idx_audit_entries_entity', columns: {#entityType, #entityId})
class AuditEntries extends Table with SyncableColumns {
  TextColumn get userId => text().nullable()();
  TextColumn get deviceId => text().nullable()();

  /// e.g. 'invoice.void', 'stock.adjust', 'price.change'.
  TextColumn get action => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();

  /// JSON with before/after values or context.
  TextColumn get detail => text().nullable()();
}
