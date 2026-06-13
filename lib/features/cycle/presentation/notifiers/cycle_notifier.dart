import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/app_database.dart';
import '../../data/datasources/cycle_dao.dart';
import '../../data/repositories/cycle_repository_impl.dart';
import '../../domain/entities/cycle.dart';
import '../../domain/repositories/i_cycle_repository.dart';
import '../../domain/use_cases/delete_cycle_use_case.dart';
import '../../domain/use_cases/save_cycle_use_case.dart';
import '../../domain/use_cases/update_cycle_use_case.dart';

part 'cycle_notifier.g.dart';

@riverpod
CycleDao _cycleDao(Ref ref) => ref.watch(appDatabaseProvider).cycleDao;

@riverpod
ICycleRepository cycleRepository(Ref ref) =>
    CycleRepositoryImpl(dao: ref.watch(_cycleDaoProvider));

@riverpod
SaveCycleUseCase saveCycleUseCase(Ref ref) =>
    SaveCycleUseCase(repo: ref.watch(cycleRepositoryProvider));

@riverpod
UpdateCycleUseCase updateCycleUseCase(Ref ref) =>
    UpdateCycleUseCase(repo: ref.watch(cycleRepositoryProvider));

@riverpod
DeleteCycleUseCase deleteCycleUseCase(Ref ref) =>
    DeleteCycleUseCase(repo: ref.watch(cycleRepositoryProvider));

@riverpod
class CycleNotifier extends _$CycleNotifier {
  @override
  Stream<List<Cycle>> build() {
    return ref.watch(cycleRepositoryProvider).watchCycles();
  }

  Future<void> saveCycle(Cycle cycle) async {
    try {
      await ref.read(saveCycleUseCaseProvider).execute(cycle);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      ref.invalidateSelf(); // recover calendar stream
      rethrow; // let caller handle error display
    }
  }

  Future<void> updateCycle(Cycle cycle) async {
    try {
      await ref.read(updateCycleUseCaseProvider).execute(cycle);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      ref.invalidateSelf(); // recover calendar stream
      rethrow; // let caller handle error display
    }
  }

  Future<void> deleteCycle(int id) async {
    try {
      await ref.read(deleteCycleUseCaseProvider).execute(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      ref.invalidateSelf(); // recover calendar stream
      rethrow;
    }
  }
}
