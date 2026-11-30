import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

/// Layout for printed documents (invoice, receipt, delivery note...).
class DocumentTemplates extends Table with SyncableColumns {
  /// invoice | receipt | deliveryNote | purchaseOrder
  TextColumn get kind => text()();
  TextColumn get name => text()();

  /// Template definition (JSON or markup).
  TextColumn get body => text()();

  /// a4 | a5 | thermal80 | thermal58
  TextColumn get paperSize => text().withDefault(const Constant('a4'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}
