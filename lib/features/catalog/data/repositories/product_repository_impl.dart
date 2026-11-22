import 'package:drift/drift.dart' show Value;

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/sync/outbox/outbox_writer.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/pagination/page.dart';
import '../../../../kernel/time/clock.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../local/daos/product_dao.dart';
import '../mappers/product_mapper.dart';

final class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required ProductDao dao,
    required TransactionRunner transactions,
    required OutboxWriter outbox,
    required Clock clock,
    String? deviceId,
  })  : _dao = dao,
        _tx = transactions,
        _outbox = outbox,
        _clock = clock,
        _deviceId = deviceId;

  static const _type = 'product';

  final ProductDao _dao;
  final TransactionRunner _tx;
  final OutboxWriter _outbox;
  final Clock _clock;
  final String? _deviceId;

  @override
  Future<Product?> findById(EntityId id) async {
    final row = await _dao.findById(id.value);
    return row == null ? null : ProductMapper.toEntity(row);
  }

  @override
  Future<Page<Product>> search({
    String query = '',
    EntityId? categoryId,
    bool includeInactive = false,
    PageRequest page = const PageRequest(),
  }) async {
    final rows = await _dao.search(
      query: query,
      categoryId: categoryId?.value,
      includeInactive: includeInactive,
      limit: page.limit,
      offset: page.offset,
    );
    final total = await _dao.count(
      query: query,
      categoryId: categoryId?.value,
      includeInactive: includeInactive,
    );
    return Page<Product>(
      items: [for (final r in rows) ProductMapper.toEntity(r)],
      request: page,
      total: total,
    );
  }

  @override
  Future<bool> skuExists(String sku, {EntityId? excluding}) =>
      _dao.skuExists(sku, excludingId: excluding?.value);

  @override
  Future<void> insert(Product product) async {
    final now = _clock.now();
    await _tx.run(() async {
      await _dao.insert(ProductMapper.toCompanion(
        product,
        createdAt: now,
        updatedAt: now,
        version: 1,
        deviceId: _deviceId,
      ));
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: product.id,
        operation: OutboxOperation.insert,
        payload: ProductMapper.toJson(product, version: 1),
      ));
    });
  }

  @override
  Future<void> update(Product product) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(product.id.value);
      if (row == null) throw const NotFoundException('Product not found.');
      final v = row.version + 1;
      await _dao.update(
        product.id.value,
        ProductMapper.toCompanion(
          product,
          updatedAt: now,
          version: v,
          deviceId: _deviceId,
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: product.id,
        operation: OutboxOperation.update,
        payload: ProductMapper.toJson(product, version: v),
      ));
    });
  }

  @override
  Future<void> archive(EntityId id) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(id.value);
      if (row == null) throw const NotFoundException('Product not found.');
      final v = row.version + 1;
      await _dao.update(
        id.value,
        db.ProductsCompanion(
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
