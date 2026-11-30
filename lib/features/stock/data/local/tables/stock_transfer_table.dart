import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class StockTransfers extends Table with SyncableColumns {
  TextColumn get number => text()();
  TextColumn get fromWarehouseId => text()();
  TextColumn get toWarehouseId => text()();

  /// draft | inTransit | received | cancelled
  TextColumn get status => text().withDefault(const Constant('draft'))();
  DateTimeColumn get transferredAt => dateTime()();
  TextColumn get note => text().nullable()();
}

class StockTransferLines extends Table with SyncableColumns {
  TextColumn get transferId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();
  IntColumn get quantityThousandths => integer()();
}
