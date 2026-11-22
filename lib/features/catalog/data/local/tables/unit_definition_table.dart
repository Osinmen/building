import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class UnitDefinitions extends Table with SyncableColumns {
  TextColumn get productId => text()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get fromUnit => text()();
  TextColumn get toUnit => text()();
  IntColumn get numerator => integer()();
  IntColumn get denominator => integer()();
}
