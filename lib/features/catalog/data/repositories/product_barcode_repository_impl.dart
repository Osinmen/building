import 'package:drift/drift.dart' show Value;

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/sync/outbox/outbox_writer.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/time/clock.dart';
import '../../domain/entities/product_barcode.dart';
import '../../domain/repositories/product_barcode_repository.dart';
import '../local/daos/product_barcode_dao.dart';
import '../mappers/product_barcode_mapper.dart';

final class ProductBarcodeRepositoryImpl implements ProductBarcodeRepository {
  const ProductBarcodeRepositoryImpl({
    required ProductBarcodeDao dao,
    required TransactionRunner transactions,
    required OutboxWriter outbox,
    required Clock clock,
    String? deviceId,
  })  : _dao = dao,
        _tx = transactions,
        _outbox = outbox,
        _clock = clock,
        _deviceId = deviceId;

  static const _type = 'product_barcode';

  final ProductBarcodeDao _dao;
  final TransactionRunner _tx;
  final OutboxWriter _outbox;
  final Clock _clock;
  final String? _deviceId;

  @override
  Future<ProductBarcode?> findByBarcode(String barcode) async {
    final row = await _dao.findByBarcode(barcode);
    return row == null ? null : ProductBarcodeMapper.toEntity(row);
  }

  @override
  Future<List<ProductBarcode>> forProduct(EntityId productId) async => [
        for (final r in await _dao.forProduct(productId.value))
          ProductBarcodeMapper.toEntity(r),
      ];

  @override
  Future<void> insert(ProductBarcode barcode) async {
    final now = _clock.now();
    await _tx.run(() async {
      await _dao.insert(ProductBarcodeMapper.toCompanion(
        barcode,
        createdAt: now,
        updatedAt: now,
        version: 1,
        deviceId: _deviceId,
      ));
      await _outbox.enqueue(OutboxMessage(
        entityType: _type,
        entityId: barcode.id,
        operation: OutboxOperation.insert,
        payload: ProductBarcodeMapper.toJson(barcode, version: 1),
      ));
    });
  }

  @override
  Future<void> archive(EntityId id) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(id.value);
      if (row == null) throw const NotFoundException('Barcode not found.');
      final v = row.version + 1;
      await _dao.update(
        id.value,
        db.ProductBarcodesCompanion(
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
