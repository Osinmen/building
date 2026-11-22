import '../../../../core/errors/exceptions.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/pagination/page.dart';
import '../../../../kernel/result/result.dart';
import '../entities/product.dart';
import '../repositories/product_barcode_repository.dart';
import '../repositories/product_repository.dart';

/// Search by name or SKU. If the text is exactly a scanned barcode, that
/// product is returned first (so a barcode scanner works in the same box).
final class SearchProducts {
  const SearchProducts({
    required ProductRepository products,
    required ProductBarcodeRepository barcodes,
  })  : _products = products,
        _barcodes = barcodes;

  final ProductRepository _products;
  final ProductBarcodeRepository _barcodes;

  Future<Result<Page<Product>>> call({
    String query = '',
    EntityId? categoryId,
    bool includeInactive = false,
    PageRequest page = const PageRequest(),
  }) =>
      guardResult(() async {
        final text = query.trim();

        if (text.isNotEmpty && page.offset == 0) {
          final hit = await _barcodes.findByBarcode(text);
          if (hit != null) {
            final product = await _products.findById(hit.productId);
            if (product != null && (includeInactive || product.isActive)) {
              return Page<Product>(
                items: [product],
                request: page,
                total: 1,
              );
            }
          }
        }

        return _products.search(
          query: text,
          categoryId: categoryId,
          includeInactive: includeInactive,
          page: page,
        );
      });
}
