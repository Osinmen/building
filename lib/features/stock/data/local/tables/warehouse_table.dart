import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class Warehouses extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}
