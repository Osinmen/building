import '../../../../kernel/ids/entity_id.dart';
import '../entities/product_barcode.dart';

abstract interface class ProductBarcodeRepository {
  Future<ProductBarcode?> findByBarcode(String barcode);
  Future<List<ProductBarcode>> forProduct(EntityId productId);
  Future<void> insert(ProductBarcode barcode);
  Future<void> archive(EntityId id);
}
