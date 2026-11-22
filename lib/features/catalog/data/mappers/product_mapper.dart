import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/config/app_config.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../../../kernel/quantity/quantity.dart';
import '../../domain/entities/product.dart';

abstract final class ProductMapper {
  static Product toEntity(db.Product r) {
    const currency = AppConfig.defaultCurrency;
    return Product(
      id: EntityId.parse(r.id),
      name: r.name,
      baseUnit: r.baseUnit,
      costPrice: Money.minor(r.costPriceMinor, currency),
      salePrice: Money.minor(r.salePriceMinor, currency),
      sku: r.sku,
      categoryId: r.categoryId == null ? null : EntityId.parse(r.categoryId!),
      trackStock: r.trackStock,
      reorderLevel: r.reorderLevelThousandths == null
          ? null
          : Quantity.thousandths(r.reorderLevelThousandths!, r.baseUnit),
      isActive: r.isActive,
    );
  }

  /// Pass [createdAt] only when inserting; on update leave it null so the
  /// original value is kept.
  static db.ProductsCompanion toCompanion(
    Product p, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
  }) =>
      db.ProductsCompanion(
        id: Value(p.id.value),
        name: Value(p.name),
        sku: Value(p.sku),
        categoryId: Value(p.categoryId?.value),
        baseUnit: Value(p.baseUnit),
        costPriceMinor: Value(p.costPrice.minorUnits),
        salePriceMinor: Value(p.salePrice.minorUnits),
        trackStock: Value(p.trackStock),
        reorderLevelThousandths: Value(p.reorderLevel?.thousandths),
        isActive: Value(p.isActive),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  /// Snapshot sent to the sync outbox. Money = minor units, quantity =
  /// thousandths; never doubles.
  static Map<String, Object?> toJson(Product p, {required int version}) => {
        'id': p.id.value,
        'name': p.name,
        'sku': p.sku,
        'categoryId': p.categoryId?.value,
        'baseUnit': p.baseUnit,
        'costPriceMinor': p.costPrice.minorUnits,
        'salePriceMinor': p.salePrice.minorUnits,
        'trackStock': p.trackStock,
        'reorderLevelThousandths': p.reorderLevel?.thousandths,
        'isActive': p.isActive,
        'version': version,
      };
}
