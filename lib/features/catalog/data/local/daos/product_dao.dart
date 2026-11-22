import 'package:drift/drift.dart';

import '../../../../../app/database/app_database.dart' as db;

final class ProductDao {
  const ProductDao(this._db);

  final db.AppDatabase _db;

  Future<db.Product?> findById(String id) => (_db.select(_db.products)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
      .getSingleOrNull();

  Future<List<db.Product>> search({
    required String query,
    required String? categoryId,
    required bool includeInactive,
    required int limit,
    required int offset,
  }) {
    final stmt = _db.select(_db.products)
      ..where((t) => _where(t, query, categoryId, includeInactive))
      ..orderBy([(t) => OrderingTerm.asc(t.name)])
      ..limit(limit, offset: offset);
    return stmt.get();
  }

  Future<int> count({
    required String query,
    required String? categoryId,
    required bool includeInactive,
  }) async {
    final total = _db.products.id.count();
    final stmt = _db.selectOnly(_db.products)
      ..addColumns([total])
      ..where(_where(_db.products, query, categoryId, includeInactive));
    final row = await stmt.getSingle();
    return row.read(total) ?? 0;
  }

  Future<bool> skuExists(String sku, {String? excludingId}) async {
    final stmt = _db.select(_db.products)
      ..where((t) {
        Expression<bool> e = t.sku.equals(sku) & t.deletedAt.isNull();
        if (excludingId != null) e = e & t.id.equals(excludingId).not();
        return e;
      })
      ..limit(1);
    return (await stmt.get()).isNotEmpty;
  }

  Future<void> insert(db.ProductsCompanion row) async {
    await _db.into(_db.products).insert(row);
  }

  Future<void> update(String id, db.ProductsCompanion changes) async {
    await (_db.update(_db.products)..where((t) => t.id.equals(id)))
        .write(changes);
  }

  Expression<bool> _where(
    db.$ProductsTable t,
    String query,
    String? categoryId,
    bool includeInactive,
  ) {
    Expression<bool> e = t.deletedAt.isNull();
    if (!includeInactive) e = e & t.isActive.equals(true);
    if (categoryId != null) e = e & t.categoryId.equals(categoryId);
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final pattern = '%$q%';
      e = e & (t.name.lower().like(pattern) | t.sku.lower().like(pattern));
    }
    return e;
  }
}
