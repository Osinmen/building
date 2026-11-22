import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart' as db;
import '../../../../kernel/ids/entity_id.dart';
import '../../domain/entities/category.dart';

abstract final class CategoryMapper {
  static Category toEntity(db.Category r) => Category(
        id: EntityId.parse(r.id),
        name: r.name,
        parentId: r.parentId == null ? null : EntityId.parse(r.parentId!),
      );

  static db.CategoriesCompanion toCompanion(
    Category c, {
    required DateTime updatedAt,
    required int version,
    DateTime? createdAt,
    String? deviceId,
  }) =>
      db.CategoriesCompanion(
        id: Value(c.id.value),
        name: Value(c.name),
        parentId: Value(c.parentId?.value),
        createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
        updatedAt: Value(updatedAt),
        version: Value(version),
        updatedByDevice: Value(deviceId),
      );

  static Map<String, Object?> toJson(Category c, {required int version}) => {
        'id': c.id.value,
        'name': c.name,
        'parentId': c.parentId?.value,
        'version': version,
      };
}
