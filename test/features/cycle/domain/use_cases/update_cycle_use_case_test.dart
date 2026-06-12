import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:period_tracker/features/cycle/domain/entities/bleeding_intensity.dart';
import 'package:period_tracker/features/cycle/domain/entities/cycle.dart';
import 'package:period_tracker/features/cycle/domain/repositories/i_cycle_repository.dart';
import 'package:period_tracker/features/cycle/domain/use_cases/update_cycle_use_case.dart';

class _MockCycleRepository extends Mock implements ICycleRepository {}

void main() {
  late _MockCycleRepository mockRepo;
  late UpdateCycleUseCase useCase;

  setUp(() {
    mockRepo = _MockCycleRepository();
    useCase = UpdateCycleUseCase(repo: mockRepo);
  });

  test('delegates to repository.updateCycle', () async {
    final cycle = Cycle(
      id: 1,
      startDate: DateTime.utc(2026, 6, 10),
      endDate: DateTime.utc(2026, 6, 15),
      bleedingIntensity: BleedingIntensity.light,
    );
    when(() => mockRepo.updateCycle(cycle)).thenAnswer((_) async {});

    await useCase.execute(cycle);

    verify(() => mockRepo.updateCycle(cycle)).called(1);
  });
}
