import 'package:drift/drift.dart' show Value;

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/sync/outbox/outbox_writer.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/time/clock.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../local/daos/category_dao.dart';
import '../mappers/category_mapper.dart';

final class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl({
    required CategoryDao dao,
    required TransactionRunner transactions,
    required OutboxWriter outbox,
    required Clock clock,
    String? deviceId,
  })  : _dao = dao,
        _tx = transactions,
        _outbox = outbox,
        _clock = clock,
        _deviceId = deviceId;

  static const _type = 'category';

  final CategoryDao _dao;
  final TransactionRunner _tx;
  final OutboxWriter _outbox;
  final Clock _clock;
  final String? _deviceId;

  @override
  Future<List<Category>> all() async =>
      [for (final r in await _dao.all()) CategoryMapper.toEntity(r)];

  @override
  Future<Category?> findById(EntityId id) async {
    final row = await _dao.findById(id.value);
    return row == null ? null : CategoryMapper.toEntity(row);
  }

  @override
  Future<void> insert(Category category) async {
    final now = _clock.now();
    await _tx.run(() async {
      await _dao.insert(CategoryMapper.toCompanion(
        category,
        createdAt: now,
        updatedAt: now,
        version: 1,
        deviceId: _deviceId,
      ));
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: category.id,
        operation: OutboxOperation.insert,
        payload: CategoryMapper.toJson(category, version: 1),
      ));
    });
  }

  @override
  Future<void> update(Category category) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(category.id.value);
      if (row == null) throw const NotFoundException('Category not found.');
      final v = row.version + 1;
      await _dao.update(
        category.id.value,
        CategoryMapper.toCompanion(
          category,
          updatedAt: now,
          version: v,
          deviceId: _deviceId,
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: category.id,
        operation: OutboxOperation.update,
        payload: CategoryMapper.toJson(category, version: v),
      ));
    });
  }

  @override
  Future<void> archive(EntityId id) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(id.value);
      if (row == null) throw const NotFoundException('Category not found.');
      final v = row.version + 1;
      await _dao.update(
        id.value,
        db.CategoriesCompanion(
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
