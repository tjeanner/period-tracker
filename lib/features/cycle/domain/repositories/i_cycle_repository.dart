import '../entities/cycle.dart';

abstract class ICycleRepository {
  Stream<List<Cycle>> watchCycles();
  Future<void> saveCycle(Cycle cycle);
  Future<void> updateCycle(Cycle cycle);
  Future<void> deleteCycle(int id);
}
