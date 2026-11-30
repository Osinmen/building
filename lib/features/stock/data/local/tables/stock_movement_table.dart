import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Append-only ledger. Never edited or deleted: to correct a mistake, post
/// an opposite movement. quantityThousandths is signed (+ in, - out) and is
/// always in the product's base unit.
@TableIndex(name: 'idx_stock_movements_product', columns: {#productId, #warehouseId})
class StockMovements extends Table with SyncableColumns {
  TextColumn get productId => text()();
  TextColumn get warehouseId => text()();

  /// StockMovementType name, e.g. 'sale'.
  TextColumn get type => text()();
  IntColumn get quantityThousandths => integer()();
  TextColumn get unit => text()();
  DateTimeColumn get occurredAt => dateTime()();

  /// What caused it, e.g. 'sale_invoice:<id>'.
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();

  /// Cost of one base unit (for stock valuation).
  IntColumn get unitCostMinor => integer().nullable()();
}
