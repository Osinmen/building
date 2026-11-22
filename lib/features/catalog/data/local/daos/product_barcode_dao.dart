import 'package:drift/drift.dart' as drift;

import '../../../../../app/database/app_database.dart' as db;

final class ProductBarcodeDao {
  const ProductBarcodeDao(this._db);

  final db.AppDatabase _db;

  Future<db.ProductBarcode?> findByBarcode(String barcode) =>
      (_db.select(_db.productBarcodes)
            ..where((t) => drift.Expression.and([
                  t.barcode.equals(barcode),
                  t.deletedAt.isNull(),
                ]))
            ..limit(1))
          .getSingleOrNull();

  Future<List<db.ProductBarcode>> forProduct(String productId) =>
      (_db.select(_db.productBarcodes)
            ..where((t) => drift.Expression.and([
                  t.productId.equals(productId),
                  t.deletedAt.isNull(),
                ])))
          .get();

  Future<db.ProductBarcode?> findById(String id) =>
      (_db.select(_db.productBarcodes)
            ..where((t) => drift.Expression.and([
                  t.id.equals(id),
                  t.deletedAt.isNull(),
                ])))
          .getSingleOrNull();

  Future<void> insert(db.ProductBarcodesCompanion row) async {
    await _db.into(_db.productBarcodes).insert(row);
  }

  Future<void> update(String id, db.ProductBarcodesCompanion changes) async {
    await (_db.update(_db.productBarcodes)..where((t) => t.id.equals(id)))
        .write(changes);
  }
}
