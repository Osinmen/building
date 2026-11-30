import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Append-only. What we owe a supplier = sum of amountMinor.
/// Positive = we owe more (goods received); negative = we owe less
/// (payment, return).
@TableIndex(name: 'idx_supplier_ledger_supplier', columns: {#supplierId})
class SupplierLedgerEntries extends Table with SyncableColumns {
  TextColumn get supplierId => text()();

  /// opening | receipt | payment | return | adjustment
  TextColumn get entryType => text()();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();
}
