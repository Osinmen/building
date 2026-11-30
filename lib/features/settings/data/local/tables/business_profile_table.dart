import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// The shop's own details. Normally one row.
class BusinessProfiles extends Table with SyncableColumns {
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get taxId => text().nullable()();
  TextColumn get currencyCode => text().withDefault(const Constant('NGN'))();

  /// Printed at the bottom of receipts.
  TextColumn get receiptFooter => text().nullable()();
}
