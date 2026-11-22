import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class ProductBarcodes extends Table with SyncableColumns {
  TextColumn get productId => text()();
  TextColumn get barcode => text()();
}
