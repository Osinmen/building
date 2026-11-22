import 'package:drift/drift.dart' show Value;

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/sync/outbox/outbox_writer.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/time/clock.dart';
import '../../domain/entities/unit_definition.dart';
import '../../domain/repositories/unit_definition_repository.dart';
import '../local/daos/unit_definition_dao.dart';
import '../mappers/unit_definition_mapper.dart';

final class UnitDefinitionRepositoryImpl implements UnitDefinitionRepository {
  const UnitDefinitionRepositoryImpl({
    required UnitDefinitionDao dao,
    required TransactionRunner transactions,
    required OutboxWriter outbox,
    required Clock clock,
    String? deviceId,
  })  : _dao = dao,
        _tx = transactions,
        _outbox = outbox,
        _clock = clock,
        _deviceId = deviceId;

  static const _type = 'unit_definition';

  final UnitDefinitionDao _dao;
  final TransactionRunner _tx;
  final OutboxWriter _outbox;
  final Clock _clock;
  final String? _deviceId;

  @override
  Future<List<UnitDefinition>> forProduct(EntityId productId) async => [
        for (final r in await _dao.forProduct(productId.value))
          UnitDefinitionMapper.toEntity(r),
      ];

  @override
  Future<void> insert(UnitDefinition unit) async {
    final now = _clock.now();
    await _tx.run(() async {
      await _dao.insert(UnitDefinitionMapper.toCompanion(
        unit,
        createdAt: now,
        updatedAt: now,
        version: 1,
        deviceId: _deviceId,
      ));
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: unit.id,
        operation: OutboxOperation.insert,
        payload: UnitDefinitionMapper.toJson(unit, version: 1),
      ));
    });
  }

  @override
  Future<void> update(UnitDefinition unit) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(unit.id.value);
      if (row == null) throw const NotFoundException('Unit not found.');
      final v = row.version + 1;
      await _dao.update(
        unit.id.value,
        UnitDefinitionMapper.toCompanion(
          unit,
          updatedAt: now,
          version: v,
          deviceId: _deviceId,
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: unit.id,
        operation: OutboxOperation.update,
        payload: UnitDefinitionMapper.toJson(unit, version: v),
      ));
    });
  }

  @override
  Future<void> archive(EntityId id) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(id.value);
      if (row == null) throw const NotFoundException('Unit not found.');
      final v = row.version + 1;
      await _dao.update(
        id.value,
        db.UnitDefinitionsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          version: Value(v),
          updatedByDevice: Value(_deviceId),
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: id,
        operation: OutboxOperation.delete,
        payload: {
          'id': id.value,
          'deletedAt': now.toIso8601String(),
          'version': v,
        },
      ));
    });
  }
}
