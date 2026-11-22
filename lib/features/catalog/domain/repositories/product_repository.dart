import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/pagination/page.dart';
import '../entities/product.dart';

/// Implementations throw AppException (see core/errors); use cases wrap
/// calls with guardResult.
abstract interface class ProductRepository {
  Future<Product?> findById(EntityId id);

  /// Matches name or SKU (case-insensitive). Excludes archived products.
  Future<Page<Product>> search({
    String query = '',
    EntityId? categoryId,
    bool includeInactive = false,
    PageRequest page = const PageRequest(),
  });

  Future<bool> skuExists(String sku, {EntityId? excluding});

  Future<void> insert(Product product);
  Future<void> update(Product product);

  /// Soft delete (so the delete can sync).
  Future<void> archive(EntityId id);
}
