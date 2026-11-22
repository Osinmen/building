import '../../../../kernel/result/result.dart';
import '../entities/product.dart';

/// Rules every product must satisfy. Returns null when valid.
Failure? validateProduct(Product p) {
  if (p.name.trim().isEmpty) {
    return const ValidationFailure('Product name is required.', field: 'name');
  }
  if (p.baseUnit.trim().isEmpty) {
    return const ValidationFailure('Base unit is required.', field: 'baseUnit');
  }
  if (p.costPrice.isNegative) {
    return const ValidationFailure(
      'Cost price cannot be negative.',
      field: 'costPrice',
    );
  }
  if (p.salePrice.isNegative) {
    return const ValidationFailure(
      'Sale price cannot be negative.',
      field: 'salePrice',
    );
  }
  if (p.costPrice.currency != p.salePrice.currency) {
    return const ValidationFailure(
      'Cost and sale price must use the same currency.',
      field: 'salePrice',
    );
  }
  final reorder = p.reorderLevel;
  if (reorder != null) {
    if (reorder.isNegative) {
      return const ValidationFailure(
        'Reorder level cannot be negative.',
        field: 'reorderLevel',
      );
    }
    if (reorder.unit != p.baseUnit) {
      return const ValidationFailure(
        'Reorder level must be in the base unit.',
        field: 'reorderLevel',
      );
    }
  }
  return null;
}
