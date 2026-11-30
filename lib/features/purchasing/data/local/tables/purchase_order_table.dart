import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class PurchaseOrders extends Table with SyncableColumns {
  TextColumn get number => text()();
  TextColumn get supplierId => text()();
  TextColumn get warehouseId => text()();

  /// draft | ordered | partiallyReceived | received | cancelled
  TextColumn get status => text().withDefault(const Constant('draft'))();
  DateTimeColumn get orderedAt => dateTime()();
  DateTimeColumn get expectedAt => dateTime().nullable()();
  IntColumn get subtotalMinor => integer().withDefault(const Constant(0))();
  IntColumn get taxMinor => integer().withDefault(const Constant(0))();
  IntColumn get totalMinor => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}

class PurchaseOrderLines extends Table with SyncableColumns {
  TextColumn get orderId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();
  IntColumn get quantityThousandths => integer()();
  IntColumn get baseQuantityThousandths => integer()();

  /// Cost of one [unit].
  IntColumn get unitCostMinor => integer()();
  IntColumn get lineTotalMinor => integer()();

  /// How much has arrived so far, in base unit.
  IntColumn get receivedBaseThousandths =>
      integer().withDefault(const Constant(0))();
}
