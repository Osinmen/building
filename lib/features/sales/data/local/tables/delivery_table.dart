import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Delivering an invoice's goods to the customer (truck trips, riders).
class Deliveries extends Table with SyncableColumns {
  TextColumn get invoiceId => text()();

  /// pending | dispatched | delivered | cancelled
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get address => text().nullable()();
  TextColumn get driverName => text().nullable()();
  TextColumn get vehicleNumber => text().nullable()();
  IntColumn get feeMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get dispatchedAt => dateTime().nullable()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}
