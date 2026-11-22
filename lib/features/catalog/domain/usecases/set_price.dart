import '../../../../core/errors/exceptions.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../../../kernel/result/result.dart';
import '../../../../kernel/time/clock.dart';
import '../entities/price_list.dart';
import '../repositories/price_list_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/unit_definition_repository.dart';

/// Sets the price of ONE [unit] of a product in a price list. The unit must
/// be the product's base unit or one of its defined units (bag, ton...).
final class SetPrice {
  const SetPrice({
    required PriceListRepository priceLists,
    required ProductRepository products,
    required UnitDefinitionRepository units,
    required Clock clock,
  })  : _priceLists = priceLists,
        _products = products,
        _units = units,
        _clock = clock;

  final PriceListRepository _priceLists;
  final ProductRepository _products;
  final UnitDefinitionRepository _units;
  final Clock _clock;

  Future<Result<PriceListItem>> call({
    required EntityId priceListId,
    required EntityId productId,
    required String unit,
    required Money price,
  }) async {
    final cleanUnit = unit.trim();
    if (cleanUnit.isEmpty) {
      return const Result<PriceListItem>.err(
        ValidationFailure('Unit is required.', field: 'unit'),
      );
    }
    if (price.isNegative) {
      return const Result<PriceListItem>.err(
        ValidationFailure('Price cannot be negative.', field: 'price'),
      );
    }

    // Null means everything checked out.
    final checked = await guardResult<Failure?>(() async {
      if (await _priceLists.findById(priceListId) == null) {
        throw const NotFoundException('Price list not found.');
      }
      final product = await _products.findById(productId);
      if (product == null) {
        throw const NotFoundException('Product not found.');
      }
      if (cleanUnit != product.baseUnit) {
        final defined = await _units.forProduct(productId);
        if (!defined.any((d) => d.conversion.fromUnit == cleanUnit)) {
          return ValidationFailure(
            'This product has no "$cleanUnit" unit.',
            field: 'unit',
          );
        }
      }
      return null;
    });
    switch (checked) {
      case Err(:final failure):
        return Result<PriceListItem>.err(failure);
      case Ok(:final value):
        if (value != null) return Result<PriceListItem>.err(value);
    }

    final item = PriceListItem(
      id: EntityId.generate(now: _clock.now()),
      priceListId: priceListId,
      productId: productId,
      unit: cleanUnit,
      price: price,
    );
    return guardResult(() async {
      await _priceLists.setPrice(item);
      return item;
    });
  }
}
