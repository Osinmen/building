import 'package:drift/drift.dart';

/// Columns every business table shares so it can be synced.
/// Use:  class Products extends Table with SyncableColumns { ... }
///
/// - Rows are never hard-deleted; set [deletedAt] so the delete can sync.
/// - [version] goes up by 1 on every edit; the conflict resolver compares it.
/// - Times are stored as UTC (see kernel Clock).
mixin SyncableColumns on Table {
  /// EntityId string, generated on the device.
  TextColumn get id => text()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  IntColumn get version => integer().withDefault(const Constant(1))();

  /// Which device made the last change (helps resolve conflicts).
  TextColumn get updatedByDevice => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
