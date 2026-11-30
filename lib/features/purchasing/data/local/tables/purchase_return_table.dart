import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class PurchaseReturns extends Table with SyncableColumns {
  TextColumn get number => text()();
  TextColumn get supplierId => text()();
  TextColumn get warehouseId => text()();
  DateTimeColumn get returnedAt => dateTime()();
  IntColumn get totalMinor => integer().withDefault(const Constant(0))();
  TextColumn get reason => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}

class PurchaseReturnLines extends Table with SyncableColumns {
  TextColumn get returnId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();
  IntColumn get quantityThousandths => integer()();
  IntColumn get baseQuantityThousandths => integer()();
  IntColumn get unitCostMinor => integer()();
  IntColumn get lineTotalMinor => integer()();
}
