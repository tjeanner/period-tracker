import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/cycle.dart';

class CycleMapper {
  static Cycle toDomain(CycleData data) => Cycle(
    id: data.id,
    startDate: data.startDate,
    endDate: data.endDate,
  );

  static CyclesCompanion toInsertCompanion(Cycle cycle) {
    final now = DateTime.now();
    return CyclesCompanion.insert(
      startDate: cycle.startDate,
      endDate: Value(cycle.endDate),
      createdAt: now,
      updatedAt: now,
    );
  }
}
