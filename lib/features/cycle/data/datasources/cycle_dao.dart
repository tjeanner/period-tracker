import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';

part 'cycle_dao.g.dart';

@DriftAccessor(tables: [Cycles])
class CycleDao extends DatabaseAccessor<AppDatabase> with _$CycleDaoMixin {
  CycleDao(super.db);

  Stream<List<CycleData>> watchCycles() =>
      (select(cycles)..orderBy([(t) => OrderingTerm.desc(t.startDate)])).watch();

  Future<int> insertCycle(CyclesCompanion companion) =>
      into(cycles).insert(companion);

  Future<bool> updateCycle(CyclesCompanion companion) =>
      update(cycles).replace(companion);

  Future<int> deleteCycle(int id) =>
      (delete(cycles)..where((t) => t.id.equals(id))).go();
}
