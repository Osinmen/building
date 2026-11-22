import '../../../../kernel/ids/entity_id.dart';
import '../entities/category.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> all();
  Future<Category?> findById(EntityId id);
  Future<void> insert(Category category);
  Future<void> update(Category category);
  Future<void> archive(EntityId id);
}
