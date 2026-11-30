import 'package:drift/drift.dart';

/// Counters for document numbers (INV-A-0001, ...). Local to this device and
/// NOT synced: each device puts its own code in [prefix] so two devices never
/// issue the same number.
class NumberSequences extends Table {
  /// e.g. 'sale_invoice', 'purchase_order'.
  TextColumn get sequenceKey => text()();
  TextColumn get prefix => text().withDefault(const Constant(''))();
  IntColumn get nextValue => integer().withDefault(const Constant(1))();

  /// Zero-padding: 4 gives 0001.
  IntColumn get padding => integer().withDefault(const Constant(4))();

  @override
  Set<Column> get primaryKey => {sequenceKey};
}
