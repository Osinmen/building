import 'package:drift/drift.dart' show Value;

import '../../../../app/database/app_database.dart' as db;
import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/sync/outbox/outbox_writer.dart';
import '../../../../kernel/ids/entity_id.dart';
import '../../../../kernel/money/money.dart';
import '../../../../kernel/time/clock.dart';
import '../../domain/entities/price_list.dart';
import '../../domain/repositories/price_list_repository.dart';
import '../local/daos/price_list_dao.dart';
import '../mappers/price_list_mapper.dart';

final class PriceListRepositoryImpl implements PriceListRepository {
  const PriceListRepositoryImpl({
    required PriceListDao dao,
    required TransactionRunner transactions,
    required OutboxWriter outbox,
    required Clock clock,
    String? deviceId,
  })  : _dao = dao,
        _tx = transactions,
        _outbox = outbox,
        _clock = clock,
        _deviceId = deviceId;

  static const _listType = 'price_list';
  static const _itemType = 'price_list_item';

  final PriceListDao _dao;
  final TransactionRunner _tx;
  final OutboxWriter _outbox;
  final Clock _clock;
  final String? _deviceId;

  // ----- lists -----

  @override
  Future<List<PriceList>> all() async =>
      [for (final r in await _dao.all()) PriceListMapper.toEntity(r)];

  @override
  Future<PriceList?> findById(EntityId id) async {
    final row = await _dao.findById(id.value);
    return row == null ? null : PriceListMapper.toEntity(row);
  }

  @override
  Future<PriceList?> defaultList() async {
    final rows = await _dao.defaultLists();
    return rows.isEmpty ? null : PriceListMapper.toEntity(rows.first);
  }

  @override
  Future<void> insert(PriceList list) async {
    final now = _clock.now();
    await _tx.run(() async {
      if (list.isDefault) await _clearOtherDefaults(list.id, now);
      await _dao.insertList(PriceListMapper.toCompanion(
        list,
        createdAt: now,
        updatedAt: now,
        version: 1,
        deviceId: _deviceId,
      ));
      await _outbox.enqueue(OutboxMessage(
        entityType: _listType,
        entityId: list.id,
        operation: OutboxOperation.insert,
        payload: PriceListMapper.toJson(list, version: 1),
      ));
    });
  }

  @override
  Future<void> update(PriceList list) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(list.id.value);
      if (row == null) throw const NotFoundException('Price list not found.');
      if (list.isDefault) await _clearOtherDefaults(list.id, now);
      final v = row.version + 1;
      await _dao.updateList(
        list.id.value,
        PriceListMapper.toCompanion(
          list,
          updatedAt: now,
          version: v,
          deviceId: _deviceId,
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _listType,
        entityId: list.id,
        operation: OutboxOperation.update,
        payload: PriceListMapper.toJson(list, version: v),
      ));
    });
  }

  @override
  Future<void> archive(EntityId id) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findById(id.value);
      if (row == null) throw const NotFoundException('Price list not found.');
      final v = row.version + 1;
      await _dao.updateList(
        id.value,
        db.PriceListsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          version: Value(v),
          updatedByDevice: Value(_deviceId),
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _listType,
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

  /// Only one list may be the default; un-default the others (and sync it).
  Future<void> _clearOtherDefaults(EntityId keep, DateTime now) async {
    for (final row in await _dao.defaultLists()) {
      if (row.id == keep.value) continue;
      final v = row.version + 1;
      await _dao.updateList(
        row.id,
        db.PriceListsCompanion(
          isDefault: const Value(false),
          updatedAt: Value(now),
          version: Value(v),
          updatedByDevice: Value(_deviceId),
        ),
      );
      final changed = PriceList(
        id: EntityId.parse(row.id),
        name: row.name,
        isDefault: false,
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _listType,
        entityId: changed.id,
        operation: OutboxOperation.update,
        payload: PriceListMapper.toJson(changed, version: v),
      ));
    }
  }

  // ----- items -----

  @override
  Future<List<PriceListItem>> itemsFor(EntityId priceListId) async => [
        for (final r in await _dao.itemsFor(priceListId.value))
          PriceListMapper.itemToEntity(r),
      ];

  @override
  Future<Money?> priceFor(
    EntityId priceListId,
    EntityId productId,
    String unit,
  ) async {
    final row = await _dao.findItem(priceListId.value, productId.value, unit);
    return row == null ? null : PriceListMapper.itemToEntity(row).price;
  }

  @override
  Future<void> setPrice(PriceListItem item) async {
    final now = _clock.now();
    await _tx.run(() async {
      final existing = await _dao.findItem(
        item.priceListId.value,
        item.productId.value,
        item.unit,
        includeDeleted: true,
      );
      if (existing == null) {
        await _dao.insertItem(PriceListMapper.itemToCompanion(
          item,
          createdAt: now,
          updatedAt: now,
          version: 1,
          deviceId: _deviceId,
        ));
        await _outbox.enqueue(OutboxMessage(
          entityType: _itemType,
          entityId: item.id,
          operation: OutboxOperation.insert,
          payload: PriceListMapper.itemToJson(item, version: 1),
        ));
      } else {
        // Same list + product + unit: reuse the existing row (also revives
        // one that was removed earlier).
        final keep = PriceListItem(
          id: EntityId.parse(existing.id),
          priceListId: item.priceListId,
          productId: item.productId,
          unit: item.unit,
          price: item.price,
        );
        final v = existing.version + 1;
        await _dao.updateItem(
          existing.id,
          PriceListMapper.itemToCompanion(
            keep,
            updatedAt: now,
            version: v,
            deviceId: _deviceId,
            revive: true,
          ),
        );
        await _outbox.enqueue(OutboxMessage(
          entityType: _itemType,
          entityId: keep.id,
          operation: OutboxOperation.update,
          payload: PriceListMapper.itemToJson(keep, version: v),
        ));
      }
    });
  }

  @override
  Future<void> removePrice(EntityId itemId) async {
    final now = _clock.now();
    await _tx.run(() async {
      final row = await _dao.findItemById(itemId.value);
      if (row == null) throw const NotFoundException('Price not found.');
      final v = row.version + 1;
      await _dao.updateItem(
        itemId.value,
        db.PriceListItemsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          version: Value(v),
          updatedByDevice: Value(_deviceId),
        ),
      );
      await _outbox.enqueue(OutboxMessage(
        entityType: _itemType,
        entityId: itemId,
        operation: OutboxOperation.delete,
        payload: {
          'id': itemId.value,
          'deletedAt': now.toIso8601String(),
          'version': v,
        },
      ));
    });
  }
}
