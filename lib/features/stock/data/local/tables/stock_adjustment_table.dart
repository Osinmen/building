import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// A recorded stock correction (damage, loss, found stock...). The stock
/// change itself is posted as ledger movements; this is the paperwork.
class StockAdjustments extends Table with SyncableColumns {
  TextColumn get warehouseId => text()();
  TextColumn get reason => text()();
  DateTimeColumn get adjustedAt => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}

class StockAdjustmentLines extends Table with SyncableColumns {
  TextColumn get adjustmentId => text()();
  TextColumn get productId => text()();
  TextColumn get unit => text()();

  /// Signed change in base unit (+ found, - lost).
  IntColumn get changeThousandths => integer()();
}
