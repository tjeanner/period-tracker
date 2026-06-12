import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:period_tracker/features/cycle/domain/entities/cycle.dart';
import 'package:period_tracker/features/cycle/domain/repositories/i_cycle_repository.dart';
import 'package:period_tracker/features/cycle/domain/use_cases/save_cycle_use_case.dart';

class _MockCycleRepository extends Mock implements ICycleRepository {}

void main() {
  late _MockCycleRepository mockRepo;
  late SaveCycleUseCase useCase;

  setUp(() {
    mockRepo = _MockCycleRepository();
    useCase = SaveCycleUseCase(repo: mockRepo);
  });

  test('delegates to repository.saveCycle', () async {
    final cycle = Cycle(
      id: 0,
      startDate: DateTime.utc(2026, 6, 12),
    );
    when(() => mockRepo.saveCycle(cycle)).thenAnswer((_) async {});

    await useCase.execute(cycle);

    verify(() => mockRepo.saveCycle(cycle)).called(1);
  });
}
