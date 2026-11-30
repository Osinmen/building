import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class TaxRates extends Table with SyncableColumns {
  TextColumn get name => text()();

  /// Basis points: 750 = 7.5%.
  IntColumn get rateBp => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
