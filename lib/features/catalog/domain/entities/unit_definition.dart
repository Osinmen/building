import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/quantity/quantity.dart';

/// How a selling/buying unit relates to a product's base unit.
/// Example for cement (base unit kg): 1 bag = 50 kg
///   UnitDefinition(name: 'bag', conversion: UnitConversion('bag','kg',50,1))
final class UnitDefinition {
  const UnitDefinition({
    required this.id,
    required this.productId,
    required this.name,
    required this.conversion,
  });

  final EntityId id;
  final EntityId productId;

  /// Display name, e.g. "bag", "ton".
  final String name;

  /// fromUnit = this unit's code, toUnit = the product's base unit.
  final UnitConversion conversion;
}
