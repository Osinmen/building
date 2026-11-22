import '../../../../kernel/ids/entity_id.dart';
import '../entities/unit_definition.dart';

abstract interface class UnitDefinitionRepository {
  Future<List<UnitDefinition>> forProduct(EntityId productId);
  Future<void> insert(UnitDefinition unit);
  Future<void> update(UnitDefinition unit);
  Future<void> archive(EntityId id);
}
