import '../../../../core/errors/exceptions.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/quantity/quantity.dart';
import '../../../../kernel/result/result.dart';
import '../repositories/product_repository.dart';
import '../repositories/unit_definition_repository.dart';

/// Converts a quantity between a product's units, going through its base
/// unit: 3 bag -> 150 kg -> 0.15 ton. Each step rounds to 3 decimals, so
/// avoid converting back and forth; store stock in the base unit.
final class ConvertQuantity {
  const ConvertQuantity({
    required ProductRepository products,
    required UnitDefinitionRepository units,
  })  : _products = products,
        _units = units;

  final ProductRepository _products;
  final UnitDefinitionRepository _units;

  Future<Result<Quantity>> call({
    required EntityId productId,
    required Quantity quantity,
    required String toUnit,
  }) async {
    if (quantity.unit == toUnit) return Result.ok(quantity);

    final checked = await guardResult<Quantity?>(() async {
      final product = await _products.findById(productId);
      if (product == null) throw const NotFoundException('Product not found.');
      final defs = await _units.forProduct(productId);

      Quantity? toBase(Quantity q) {
        if (q.unit == product.baseUnit) return q;
        for (final d in defs) {
          if (d.conversion.fromUnit == q.unit) return d.conversion.convert(q);
        }
        return null;
      }

      Quantity? fromBase(Quantity base, String unit) {
        if (unit == product.baseUnit) return base;
        for (final d in defs) {
          if (d.conversion.fromUnit == unit) {
            return d.conversion.inverse.convert(base);
          }
        }
        return null;
      }

      final base = toBase(quantity);
      if (base == null) return null;
      return fromBase(base, toUnit);
    });

    switch (checked) {
      case Err(:final failure):
        return Result<Quantity>.err(failure);
      case Ok(:final value):
        if (value == null) {
          return Result<Quantity>.err(ValidationFailure(
            'Cannot convert ${quantity.unit} to $toUnit for this product.',
            field: 'unit',
          ));
        }
        return Result.ok(value);
    }
  }
}
