import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Money is stored as minor units (kobo), quantities as thousandths.
class Products extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get sku => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get baseUnit => text()();
  IntColumn get costPriceMinor => integer()();
  IntColumn get salePriceMinor => integer()();
  BoolColumn get trackStock => boolean().withDefault(const Constant(true))();
  IntColumn get reorderLevelThousandths => integer().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
