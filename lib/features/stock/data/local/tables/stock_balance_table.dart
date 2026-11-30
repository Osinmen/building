import 'package:drift/drift.dart';

/// Quick lookup of stock on hand per product + warehouse. NOT synced: it is
/// derived from the movements and can be rebuilt at any time.
class StockBalances extends Table {
  TextColumn get productId => text()();
  TextColumn get warehouseId => text()();
  TextColumn get unit => text()();
  IntColumn get onHandThousandths => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {productId, warehouseId};
}
