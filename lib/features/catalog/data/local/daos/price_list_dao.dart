import 'package:drift/drift.dart';

import '../../../../../app/database/app_database.dart' as db;

final class PriceListDao {
  const PriceListDao(this._db);

  final db.AppDatabase _db;

  // ----- lists -----

  Future<List<db.PriceList>> all() => (_db.select(_db.priceLists)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  Future<db.PriceList?> findById(String id) => (_db.select(_db.priceLists)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
      .getSingleOrNull();

  Future<List<db.PriceList>> defaultLists() => (_db.select(_db.priceLists)
        ..where((t) => t.isDefault.equals(true) & t.deletedAt.isNull()))
      .get();

  Future<void> insertList(db.PriceListsCompanion row) async {
    await _db.into(_db.priceLists).insert(row);
  }

  Future<void> updateList(String id, db.PriceListsCompanion changes) async {
    await (_db.update(_db.priceLists)..where((t) => t.id.equals(id)))
        .write(changes);
  }

  // ----- items -----

  Future<List<db.PriceListItem>> itemsFor(String priceListId) =>
      (_db.select(_db.priceListItems)
            ..where((t) => t.priceListId.equals(priceListId) & t.deletedAt.isNull()))
          .get();

  Future<db.PriceListItem?> findItemById(String id) =>
      (_db.select(_db.priceListItems)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .getSingleOrNull();

  /// With [includeDeleted] true, also finds a soft-deleted row so it can be
  /// revived (the unique key would reject a second row).
  Future<db.PriceListItem?> findItem(
    String priceListId,
    String productId,
    String unit, {
    bool includeDeleted = false,
  }) =>
      (_db.select(_db.priceListItems)
            ..where((t) {
              Expression<bool> e = t.priceListId.equals(priceListId) &
                  t.productId.equals(productId) &
                  t.unit.equals(unit);
              if (!includeDeleted) e = e & t.deletedAt.isNull();
              return e;
            }))
          .getSingleOrNull();

  Future<void> insertItem(db.PriceListItemsCompanion row) async {
    await _db.into(_db.priceListItems).insert(row);
  }

  Future<void> updateItem(String id, db.PriceListItemsCompanion changes) async {
    await (_db.update(_db.priceListItems)..where((t) => t.id.equals(id)))
        .write(changes);
  }
}
