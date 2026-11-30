import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// A physical stock count of one warehouse.
class Stocktakes extends Table with SyncableColumns {
  TextColumn get warehouseId => text()();

  /// open | completed | cancelled
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}

class StocktakeLines extends Table with SyncableColumns {
  TextColumn get stocktakeId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();

  /// What the system said at the start of the count.
  IntColumn get expectedThousandths => integer()();

  /// What was physically counted; null until counted.
  IntColumn get countedThousandths => integer().nullable()();
}
