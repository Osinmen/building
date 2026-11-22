import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart' as db;
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/quantity/quantity.dart';
import '../../domain/entities/unit_definition.dart';

abstract final class UnitDefinitionMapper {
  static UnitDefinition toEntity(db.UnitDefinition r) => UnitDefinition(
        id: EntityId.parse(r.id),
        productId: EntityId.parse(r.productId),
        name: r.name,
        conversion: UnitConversion(
          r.fromUnit,
          r.toUnit,
          r.numerator,
          r.denominator,
        ),
      );

  static db.UnitDefinitionsCompanion toCompanion(
    UnitDefinition u, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
  }) =>
      db.UnitDefinitionsCompanion(
        id: Value(u.id.value),
        productId: Value(u.productId.value),
        name: Value(u.name),
        fromUnit: Value(u.conversion.fromUnit),
        toUnit: Value(u.conversion.toUnit),
        numerator: Value(u.conversion.numerator),
        denominator: Value(u.conversion.denominator),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  static Map<String, Object?> toJson(
    UnitDefinition u, {
    required int version,
  }) =>
      {
        'id': u.id.value,
        'productId': u.productId.value,
        'name': u.name,
        'fromUnit': u.conversion.fromUnit,
        'toUnit': u.conversion.toUnit,
        'numerator': u.conversion.numerator,
        'denominator': u.conversion.denominator,
        'version': version,
      };
}
