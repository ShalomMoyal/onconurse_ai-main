import '../../../core/storage/local_store.dart';
import '../domain/drug.dart';
import 'drug_seed.dart';

class DrugRepository {
  static const _boxName = 'drugs';

  Future<List<Drug>> getAll() async {
    final box = await LocalStore.openRecords(_boxName);
    if (box.isEmpty) {
      // Seed initial data if empty
      for (final drug in seedDrugs) {
        await box.put(drug.id, drug.toMap());
      }
    }
    return box.values.map((m) => Drug.fromMap(m)).toList();
  }

  Future<void> save(Drug drug) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.put(drug.id, drug.toMap());
  }

  Future<void> delete(String id) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.delete(id);
  }
}
