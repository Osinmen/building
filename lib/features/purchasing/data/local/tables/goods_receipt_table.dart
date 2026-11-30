import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Goods that physically arrived (may or may not match a purchase order).
class GoodsReceipts extends Table with SyncableColumns {
  TextColumn get number => text()();
  TextColumn get purchaseOrderId => text().nullable()();
  TextColumn get supplierId => text()();
  TextColumn get warehouseId => text()();
  DateTimeColumn get receivedAt => dateTime()();
  IntColumn get totalMinor => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}

class GoodsReceiptLines extends Table with SyncableColumns {
  TextColumn get receiptId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();
  IntColumn get quantityThousandths => integer()();
  IntColumn get baseQuantityThousandths => integer()();
  IntColumn get unitCostMinor => integer()();
  IntColumn get lineTotalMinor => integer()();
}
