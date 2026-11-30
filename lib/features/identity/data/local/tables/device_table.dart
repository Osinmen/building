import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Every phone, tablet or PC that uses the business's data.
class Devices extends Table with SyncableColumns {
  TextColumn get name => text()();

  /// android | windows
  TextColumn get platform => text()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  /// Revoked devices are refused by the server.
  BoolColumn get isRevoked => boolean().withDefault(const Constant(false))();
}
