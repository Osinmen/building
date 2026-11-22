import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/config/app_config.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../domain/entities/price_list.dart';

abstract final class PriceListMapper {
  static PriceList toEntity(db.PriceList r) => PriceList(
        id: EntityId.parse(r.id),
        name: r.name,
        isDefault: r.isDefault,
      );

  static PriceListItem itemToEntity(db.PriceListItem r) => PriceListItem(
        id: EntityId.parse(r.id),
        priceListId: EntityId.parse(r.priceListId),
        productId: EntityId.parse(r.productId),
        unit: r.unit,
        price: Money.minor(r.priceMinor, AppConfig.defaultCurrency),
      );

  static db.PriceListsCompanion toCompanion(
    PriceList l, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
  }) =>
      db.PriceListsCompanion(
        id: Value(l.id.value),
        name: Value(l.name),
        isDefault: Value(l.isDefault),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  /// [revive] true clears deletedAt (used when a removed price is set again).
  static db.PriceListItemsCompanion itemToCompanion(
    PriceListItem i, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
    bool revive = false,
  }) =>
      db.PriceListItemsCompanion(
        id: Value(i.id.value),
        priceListId: Value(i.priceListId.value),
        productId: Value(i.productId.value),
        unit: Value(i.unit),
        priceMinor: Value(i.price.minorUnits),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        deletedAt: revive ? const Value(null) : const Value.absent(),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  static Map<String, Object?> toJson(PriceList l, {required int version}) => {
        'id': l.id.value,
        'name': l.name,
        'isDefault': l.isDefault,
        'version': version,
      };

  static Map<String, Object?> itemToJson(
    PriceListItem i, {
    required int version,
  }) =>
      {
        'id': i.id.value,
        'priceListId': i.priceListId.value,
        'productId': i.productId.value,
        'unit': i.unit,
        'priceMinor': i.price.minorUnits,
        'version': version,
      };
}
