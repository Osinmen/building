import 'package:drift/drift.dart';

import '../../../../../app/database/app_database.dart' as db;

final class CategoryDao {
  const CategoryDao(this._db);

  final db.AppDatabase _db;

  Future<List<db.Category>> all() => (_db.select(_db.categories)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  Future<db.Category?> findById(String id) => (_db.select(_db.categories)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
      .getSingleOrNull();

  Future<void> insert(db.CategoriesCompanion row) async {
    await _db.into(_db.categories).insert(row);
  }

  Future<void> update(String id, db.CategoriesCompanion changes) async {
    await (_db.update(_db.categories)..where((t) => t.id.equals(id)))
        .write(changes);
  }
}
