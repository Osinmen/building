import 'package:drift/drift.dart';

import '../../../../../app/database/app_database.dart' as db;

final class UnitDefinitionDao {
  const UnitDefinitionDao(this._db);

  final db.AppDatabase _db;

  Future<List<db.UnitDefinition>> forProduct(String productId) =>
      (_db.select(_db.unitDefinitions)
            ..where((t) => t.productId.equals(productId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  Future<db.UnitDefinition?> findById(String id) =>
      (_db.select(_db.unitDefinitions)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .getSingleOrNull();

  Future<void> insert(db.UnitDefinitionsCompanion row) async {
    await _db.into(_db.unitDefinitions).insert(row);
  }

  Future<void> update(String id, db.UnitDefinitionsCompanion changes) async {
    await (_db.update(_db.unitDefinitions)..where((t) => t.id.equals(id)))
        .write(changes);
  }
}
