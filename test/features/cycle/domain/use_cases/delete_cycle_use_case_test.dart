import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:period_tracker/features/cycle/domain/repositories/i_cycle_repository.dart';
import 'package:period_tracker/features/cycle/domain/use_cases/delete_cycle_use_case.dart';

class _MockCycleRepository extends Mock implements ICycleRepository {}

void main() {
  late _MockCycleRepository mockRepo;
  late DeleteCycleUseCase useCase;

  setUp(() {
    mockRepo = _MockCycleRepository();
    useCase = DeleteCycleUseCase(repo: mockRepo);
  });

  test('delegates to repository.deleteCycle', () async {
    when(() => mockRepo.deleteCycle(42)).thenAnswer((_) async {});

    await useCase.execute(42);

    verify(() => mockRepo.deleteCycle(42)).called(1);
  });
}
