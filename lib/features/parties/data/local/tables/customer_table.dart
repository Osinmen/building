import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class Customers extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();

  /// Most they may owe at once; null = no limit.
  IntColumn get creditLimitMinor => integer().nullable()();

  /// Their usual price list (e.g. Contractor); null = default list.
  TextColumn get priceListId => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
