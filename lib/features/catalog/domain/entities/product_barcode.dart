import '../../../../kernel/ids/entity_id.dart';

final class ProductBarcode {
  const ProductBarcode({
    required this.id,
    required this.productId,
    required this.barcode,
  });

  final EntityId id;
  final EntityId productId;
  final String barcode;
}
