import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';

/// A named set of prices, e.g. "Retail", "Contractor", "Wholesale".
final class PriceList {
  const PriceList({
    required this.id,
    required this.name,
    this.isDefault = false,
  });

  final EntityId id;
  final String name;
  final bool isDefault;
}

/// The price of ONE [unit] of a product in a price list.
final class PriceListItem {
  const PriceListItem({
    required this.id,
    required this.priceListId,
    required this.productId,
    required this.unit,
    required this.price,
  });

  final EntityId id;
  final EntityId priceListId;
  final EntityId productId;
  final String unit;
  final Money price;
}
