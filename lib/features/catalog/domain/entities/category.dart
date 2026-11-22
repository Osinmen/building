import '../../../../kernel/ids/entity_id.dart';

final class Category {
  const Category({required this.id, required this.name, this.parentId});

  final EntityId id;
  final String name;

  /// Null for a top-level category.
  final EntityId? parentId;
}
