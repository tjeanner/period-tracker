import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/cycle.dart';
import '../../domain/repositories/i_cycle_repository.dart';
import '../datasources/cycle_dao.dart';
import '../mappers/cycle_mapper.dart';

class CycleRepositoryImpl implements ICycleRepository {
  const CycleRepositoryImpl({required this._dao});
  final CycleDao _dao;

  @override
  Stream<List<Cycle>> watchCycles() {
    return _dao.watchCycles().map(
      (rows) => rows.map(CycleMapper.toDomain).toList(),
    ).handleError((Object e, StackTrace st) {
      throw DatabaseException(e.toString(), cause: e, stackTrace: st);
    });
  }

  @override
  Future<void> saveCycle(Cycle cycle) async {
    try {
      await _dao.insertCycle(CycleMapper.toInsertCompanion(cycle));
    } on Exception catch (e, st) {
      throw DatabaseException(e.toString(), cause: e, stackTrace: st);
    }
  }

  @override
  Future<void> updateCycle(Cycle cycle) async {
    try {
      final affected = await _dao.updateCycle(cycle.id, CycleMapper.toUpdateFields(cycle));
      if (affected == 0) throw DatabaseException('Cycle not found: id=${cycle.id}');
    } on DatabaseException {
      rethrow;
    } on Exception catch (e, st) {
      throw DatabaseException(e.toString(), cause: e, stackTrace: st);
    }
  }

  @override
  Future<void> deleteCycle(int id) async {
    try {
      final affected = await _dao.deleteCycle(id);
      if (affected == 0) throw DatabaseException('Cycle not found: id=$id');
    } on DatabaseException {
      rethrow;
    } on Exception catch (e, st) {
      throw DatabaseException(e.toString(), cause: e, stackTrace: st);
    }
  }
}
