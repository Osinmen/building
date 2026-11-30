import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class Roles extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 50)();

  /// JSON list of permission keys, e.g. ["sales.create","stock.adjust"].
  TextColumn get permissions => text().withDefault(const Constant('[]'))();

  /// Built-in roles (Owner, Cashier...) cannot be deleted.
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
}
