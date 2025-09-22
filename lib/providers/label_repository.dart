import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:isar/isar.dart';
import '../models/label.dart';
import '../services/database_service.dart';
import 'customer_provider.dart';

const uuid = Uuid();

final labelRepositoryProvider = Provider<LabelRepository>((ref) {
  return LabelRepository(ref);
});

class LabelRepository {
  final Ref _ref;
  LabelRepository(this._ref);

  DatabaseService get _db => _ref.read(databaseServiceProvider);

  Future<void> createLabel(Label label) async {
    if (label.labelId.isEmpty) {
      label.labelId = 'label_${uuid.v4().substring(0, 8)}';
    }
    label.createdAt = DateTime.now();
    label.updatedAt = DateTime.now();
    final isar = await _db.database;
    await isar.writeTxn(() async {
      await isar.labels.put(label);
    });
  }

  Future<List<Label>> getAllLabels() async {
    final isar = await _db.database;
    return await isar.labels.where().findAll();
  }
}
