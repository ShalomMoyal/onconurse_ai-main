import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/drug_repository.dart';
import '../domain/drug.dart';

final drugRepositoryProvider = Provider((ref) => DrugRepository());

final drugsProvider = StateNotifierProvider<DrugsNotifier, AsyncValue<List<Drug>>>((ref) {
  return DrugsNotifier(ref.watch(drugRepositoryProvider));
});

class DrugsNotifier extends StateNotifier<AsyncValue<List<Drug>>> {
  DrugsNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final DrugRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getAll());
  }

  Future<void> addDrug({
    required String genericName,
    required String brandName,
    required String classification,
    required String nursingPoints,
    String indications = '',
    String commonEffects = '',
    String seriousEffects = '',
  }) async {
    final drug = Drug(
      id: const Uuid().v4(),
      genericName: genericName,
      brandName: brandName,
      classification: classification,
      nursingPoints: nursingPoints,
      indications: indications,
      commonEffects: commonEffects,
      seriousEffects: seriousEffects,
    );
    await _repository.save(drug);
    await load();
  }

  Future<void> updateDrug(Drug drug) async {
    await _repository.save(drug);
    await load();
  }

  Future<void> deleteDrug(String id) async {
    await _repository.delete(id);
    await load();
  }
}
