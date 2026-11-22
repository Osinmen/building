import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../../../kernel/quantity/quantity.dart';

/// Something the shop sells. Stock is always held in [baseUnit] (e.g. kg);
/// other units (bag, ton) are defined by UnitDefinition. The base unit can
/// never change after creation, so it is not in [copyWith].
final class Product {
  const Product({
    required this.id,
    required this.name,
    required this.baseUnit,
    required this.costPrice,
    required this.salePrice,
    this.sku,
    this.categoryId,
    this.trackStock = true,
    this.reorderLevel,
    this.isActive = true,
  });

  final EntityId id;
  final String name;
  final String baseUnit;

  /// Price per ONE [baseUnit].
  final Money costPrice;
  final Money salePrice;

  final String? sku;
  final EntityId? categoryId;
  final bool trackStock;

  /// Low-stock warning threshold, in [baseUnit].
  final Quantity? reorderLevel;
  final bool isActive;

  Product copyWith({
    String? name,
    Money? costPrice,
    Money? salePrice,
    String? sku,
    EntityId? categoryId,
    bool? trackStock,
    Quantity? reorderLevel,
    bool? isActive,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        baseUnit: baseUnit,
        costPrice: costPrice ?? this.costPrice,
        salePrice: salePrice ?? this.salePrice,
        sku: sku ?? this.sku,
        categoryId: categoryId ?? this.categoryId,
        trackStock: trackStock ?? this.trackStock,
        reorderLevel: reorderLevel ?? this.reorderLevel,
        isActive: isActive ?? this.isActive,
      );
}
