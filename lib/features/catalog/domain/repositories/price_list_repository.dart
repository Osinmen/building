import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../entities/price_list.dart';

abstract interface class PriceListRepository {
  Future<List<PriceList>> all();
  Future<PriceList?> findById(EntityId id);
  Future<PriceList?> defaultList();
  Future<void> insert(PriceList list);
  Future<void> update(PriceList list);
  Future<void> archive(EntityId id);

  Future<List<PriceListItem>> itemsFor(EntityId priceListId);

  /// Null when this list has no price for that product/unit.
  Future<Money?> priceFor(EntityId priceListId, EntityId productId, String unit);

  /// Adds the price, or replaces it if one already exists for the
  /// same list + product + unit.
  Future<void> setPrice(PriceListItem item);
  Future<void> removePrice(EntityId itemId);
}
