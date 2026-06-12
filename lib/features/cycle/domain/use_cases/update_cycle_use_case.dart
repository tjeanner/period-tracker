import '../entities/cycle.dart';
import '../repositories/i_cycle_repository.dart';

class UpdateCycleUseCase {
  const UpdateCycleUseCase({required this._repo});
  final ICycleRepository _repo;

  Future<void> execute(Cycle cycle) => _repo.updateCycle(cycle);
}
