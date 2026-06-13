import '../repositories/i_cycle_repository.dart';

class DeleteCycleUseCase {
  const DeleteCycleUseCase({required this._repo});
  final ICycleRepository _repo;

  Future<void> execute(int id) => _repo.deleteCycle(id);
}
