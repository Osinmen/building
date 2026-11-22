import '../../../../core/errors/exceptions.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../../../kernel/quantity/quantity.dart';
import '../../../../kernel/result/result.dart';
import '../../../../kernel/time/clock.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';
import 'product_validation.dart';

final class CreateProduct {
  const CreateProduct({
    required ProductRepository products,
    required Clock clock,
  })  : _products = products,
        _clock = clock;

  final ProductRepository _products;
  final Clock _clock;

  Future<Result<Product>> call({
    required String name,
    required String baseUnit,
    required Money costPrice,
    required Money salePrice,
    String? sku,
    EntityId? categoryId,
    bool trackStock = true,
    Quantity? reorderLevel,
  }) async {
    final cleanSku = sku?.trim();
    final product = Product(
      id: EntityId.generate(now: _clock.now()),
      name: name.trim(),
      baseUnit: baseUnit.trim(),
      costPrice: costPrice,
      salePrice: salePrice,
      sku: (cleanSku == null || cleanSku.isEmpty) ? null : cleanSku,
      categoryId: categoryId,
      trackStock: trackStock,
      reorderLevel: reorderLevel,
    );

    final invalid = validateProduct(product);
    if (invalid != null) return Result<Product>.err(invalid);

    final productSku = product.sku;
    if (productSku != null) {
      final duplicate = await guardResult(() => _products.skuExists(productSku));
      switch (duplicate) {
        case Err(:final failure):
          return Result<Product>.err(failure);
        case Ok(:final value):
          if (value) {
            return const Result<Product>.err(
              ConflictFailure('Another product already uses this SKU.'),
            );
          }
      }
    }

    return guardResult(() async {
      await _products.insert(product);
      return product;
    });
  }
}
