import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart' as db;
import '../../../../kernel/ids/entity_id.dart';
import '../../domain/entities/product_barcode.dart';

abstract final class ProductBarcodeMapper {
  static ProductBarcode toEntity(db.ProductBarcode r) => ProductBarcode(
        id: EntityId.parse(r.id),
        productId: EntityId.parse(r.productId),
        barcode: r.barcode,
      );

  static db.ProductBarcodesCompanion toCompanion(
    ProductBarcode b, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
  }) =>
      db.ProductBarcodesCompanion(
        id: Value(b.id.value),
        productId: Value(b.productId.value),
        barcode: Value(b.barcode),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  static Map<String, Object?> toJson(
    ProductBarcode b, {
    required int version,
  }) =>
      {
        'id': b.id.value,
        'productId': b.productId.value,
        'barcode': b.barcode,
        'version': version,
      };
}
