import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/item.dart';
import '../services/database_service.dart';
import 'customer_provider.dart';

const uuid = Uuid();

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository(ref);
});

class ItemRepository {
  final Ref _ref;
  ItemRepository(this._ref);

  DatabaseService get _db => _ref.read(databaseServiceProvider);

  Future<void> createItem(Item item) async {
    if (item.itemId.isEmpty) {
      item.itemId = 'item_${uuid.v4().substring(0, 8)}';
    }
    item.createdAt = DateTime.now();
    item.updatedAt = DateTime.now();
    final isar = await _db.database;
    await isar.writeTxn(() async {
      await isar.items.put(item);
    });
  }
}
