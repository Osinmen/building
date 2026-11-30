import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Money received from a customer or paid to a supplier.
class Payments extends Table with SyncableColumns {
  /// customer | supplier
  TextColumn get partyType => text()();
  TextColumn get partyId => text()();
  IntColumn get amountMinor => integer()();

  /// cash | transfer | pos | cheque
  TextColumn get method => text()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get reference => text().nullable()();

  /// Which document it pays off (e.g. sale_invoice + its id); optional.
  TextColumn get appliedToType => text().nullable()();
  TextColumn get appliedToId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}
