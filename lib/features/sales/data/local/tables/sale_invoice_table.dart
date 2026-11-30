import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Not unique on [number]: two devices working offline could issue the same
/// number. Numbers carry a per-device prefix (see NumberSequences) to avoid it.
@TableIndex(name: 'idx_sale_invoices_number', columns: {#number})
@TableIndex(name: 'idx_sale_invoices_customer', columns: {#customerId})
class SaleInvoices extends Table with SyncableColumns {
  TextColumn get number => text()();

  /// Null = walk-in customer.
  TextColumn get customerId => text().nullable()();
  TextColumn get warehouseId => text()();
  TextColumn get priceListId => text().nullable()();

  /// draft | issued | voided
  TextColumn get status => text().withDefault(const Constant('draft'))();
  DateTimeColumn get issuedAt => dateTime()();
  DateTimeColumn get dueAt => dateTime().nullable()();

  IntColumn get subtotalMinor => integer().withDefault(const Constant(0))();
  IntColumn get discountMinor => integer().withDefault(const Constant(0))();
  IntColumn get taxMinor => integer().withDefault(const Constant(0))();
  IntColumn get totalMinor => integer().withDefault(const Constant(0))();

  /// Quick-lookup copy; the payments and ledger are the source of truth.
  IntColumn get amountPaidMinor => integer().withDefault(const Constant(0))();

  TextColumn get note => text().nullable()();
  TextColumn get createdByUserId => text().nullable()();
}

@TableIndex(name: 'idx_sale_invoice_lines_invoice', columns: {#invoiceId})
class SaleInvoiceLines extends Table with SyncableColumns {
  TextColumn get invoiceId => text()();
  TextColumn get productId => text()();
  TextColumn get description => text().nullable()();

  /// The unit sold in (bag, ton...) and how many of it.
  TextColumn get unit => text()();
  IntColumn get quantityThousandths => integer()();

  /// Same quantity in the product's base unit (what leaves stock).
  IntColumn get baseQuantityThousandths => integer()();

  /// Price of one [unit].
  IntColumn get unitPriceMinor => integer()();
  IntColumn get discountMinor => integer().withDefault(const Constant(0))();
  IntColumn get taxRateBp => integer().withDefault(const Constant(0))();
  IntColumn get lineTotalMinor => integer()();

  /// Cost of one base unit at the time of sale (for profit reports).
  IntColumn get unitCostMinor => integer().nullable()();
}
