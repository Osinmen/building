import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Append-only. A customer's balance = sum of amountMinor.
/// Positive = customer owes more (invoice); negative = owes less (payment,
/// return, discount). Never edited: correct mistakes with an opposite entry.
@TableIndex(name: 'idx_customer_ledger_customer', columns: {#customerId})
class CustomerLedgerEntries extends Table with SyncableColumns {
  TextColumn get customerId => text()();

  /// opening | invoice | payment | return | adjustment
  TextColumn get entryType => text()();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get occurredAt => dateTime()();

  /// The document that caused it, e.g. 'sale_invoice:<id>'.
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();
}
