import 'package:drift/drift.dart';

import '../../../../../core/database/syncable_columns.dart';

class Categories extends Table with SyncableColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get parentId => text().nullable()();
}
