import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/bleeding_intensity.dart';
import '../../domain/entities/cycle.dart';

class CycleMapper {
  static Cycle toDomain(CycleData data) => Cycle(
    id: data.id,
    startDate: data.startDate,
    endDate: data.endDate,
    bleedingIntensity: data.bleedingIntensity != null
        ? BleedingIntensity.values
            .where((e) => e.name == data.bleedingIntensity)
            .firstOrNull
        : null,
  );

  static CyclesCompanion toInsertCompanion(Cycle cycle) {
    final now = DateTime.now();
    return CyclesCompanion.insert(
      startDate: cycle.startDate,
      endDate: Value(cycle.endDate),
      bleedingIntensity: Value(cycle.bleedingIntensity?.name),
      createdAt: now,
      updatedAt: now,
    );
  }

  // Partial update: only fields that Story 2.2 can change; never touches createdAt
  static CyclesCompanion toUpdateFields(Cycle cycle) {
    return CyclesCompanion(
      endDate: Value(cycle.endDate),
      bleedingIntensity: Value(cycle.bleedingIntensity?.name),
      updatedAt: Value(DateTime.now()),
    );
  }
}
