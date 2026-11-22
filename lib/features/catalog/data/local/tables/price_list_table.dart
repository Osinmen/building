import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class PriceLists extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

class PriceListItems extends Table with SyncableColumns {
  TextColumn get priceListId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();
  IntColumn get priceMinor => integer()();

  /// Rows are soft-deleted, so setPrice revives an old row instead of
  /// inserting a duplicate (this constraint would reject it).
  @override
  List<Set<Column>> get uniqueKeys => [
        {priceListId, productId, unit},
      ];
}
