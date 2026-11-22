import '../../../../core/errors/exceptions.dart';
import '../../../../kernel/result/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';
import 'product_validation.dart';

final class UpdateProduct {
  const UpdateProduct({required ProductRepository products})
      : _products = products;

  final ProductRepository _products;

  /// [edited] is the product with the user's changes (same id).
  Future<Result<Product>> call(Product edited) async {
    final cleanSku = edited.sku?.trim();
    final product = edited.copyWith(
      name: edited.name.trim(),
      sku: (cleanSku == null || cleanSku.isEmpty) ? null : cleanSku,
    );

    final invalid = validateProduct(product);
    if (invalid != null) return Result<Product>.err(invalid);

    final existing = await guardResult(() => _products.findById(product.id));
    switch (existing) {
      case Err(:final failure):
        return Result<Product>.err(failure);
      case Ok(:final value):
        if (value == null) {
          return const Result<Product>.err(
            NotFoundFailure('Product not found.'),
          );
        }
        if (value.baseUnit != product.baseUnit) {
          return const Result<Product>.err(
            ValidationFailure(
              'The base unit of a product cannot be changed.',
              field: 'baseUnit',
            ),
          );
        }
    }

    final productSku = product.sku;
    if (productSku != null) {
      final duplicate = await guardResult(
        () => _products.skuExists(productSku, excluding: product.id),
      );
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
      await _products.update(product);
      return product;
    });
  }
}
