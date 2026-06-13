// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(_cycleDao)
final _cycleDaoProvider = _CycleDaoProvider._();

final class _CycleDaoProvider
    extends $FunctionalProvider<CycleDao, CycleDao, CycleDao>
    with $Provider<CycleDao> {
  _CycleDaoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_cycleDaoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_cycleDaoHash();

  @$internal
  @override
  $ProviderElement<CycleDao> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CycleDao create(Ref ref) {
    return _cycleDao(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CycleDao value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CycleDao>(value),
    );
  }
}

String _$_cycleDaoHash() => r'514e868f785543d141cbb504b533c411edcd1b75';

@ProviderFor(cycleRepository)
final cycleRepositoryProvider = CycleRepositoryProvider._();

final class CycleRepositoryProvider
    extends
        $FunctionalProvider<
          ICycleRepository,
          ICycleRepository,
          ICycleRepository
        >
    with $Provider<ICycleRepository> {
  CycleRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cycleRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cycleRepositoryHash();

  @$internal
  @override
  $ProviderElement<ICycleRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ICycleRepository create(Ref ref) {
    return cycleRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ICycleRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ICycleRepository>(value),
    );
  }
}

String _$cycleRepositoryHash() => r'7775757a4444f67bac3caa17f7ac17b9c093291b';

@ProviderFor(saveCycleUseCase)
final saveCycleUseCaseProvider = SaveCycleUseCaseProvider._();

final class SaveCycleUseCaseProvider
    extends
        $FunctionalProvider<
          SaveCycleUseCase,
          SaveCycleUseCase,
          SaveCycleUseCase
        >
    with $Provider<SaveCycleUseCase> {
  SaveCycleUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveCycleUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveCycleUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveCycleUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveCycleUseCase create(Ref ref) {
    return saveCycleUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveCycleUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveCycleUseCase>(value),
    );
  }
}

String _$saveCycleUseCaseHash() => r'71b58f585dace4440fab8a60971b245f80126f59';

@ProviderFor(updateCycleUseCase)
final updateCycleUseCaseProvider = UpdateCycleUseCaseProvider._();

final class UpdateCycleUseCaseProvider
    extends
        $FunctionalProvider<
          UpdateCycleUseCase,
          UpdateCycleUseCase,
          UpdateCycleUseCase
        >
    with $Provider<UpdateCycleUseCase> {
  UpdateCycleUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCycleUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCycleUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdateCycleUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateCycleUseCase create(Ref ref) {
    return updateCycleUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateCycleUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateCycleUseCase>(value),
    );
  }
}

String _$updateCycleUseCaseHash() =>
    r'c01b0e9b14d91b6aa453311c9028667ca26e8f70';

@ProviderFor(deleteCycleUseCase)
final deleteCycleUseCaseProvider = DeleteCycleUseCaseProvider._();

final class DeleteCycleUseCaseProvider
    extends
        $FunctionalProvider<
          DeleteCycleUseCase,
          DeleteCycleUseCase,
          DeleteCycleUseCase
        >
    with $Provider<DeleteCycleUseCase> {
  DeleteCycleUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteCycleUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteCycleUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteCycleUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteCycleUseCase create(Ref ref) {
    return deleteCycleUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteCycleUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteCycleUseCase>(value),
    );
  }
}

String _$deleteCycleUseCaseHash() =>
    r'638289a705db485690e3a2bdb4e4024232743e7c';

@ProviderFor(CycleNotifier)
final cycleProvider = CycleNotifierProvider._();

final class CycleNotifierProvider
    extends $StreamNotifierProvider<CycleNotifier, List<Cycle>> {
  CycleNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cycleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cycleNotifierHash();

  @$internal
  @override
  CycleNotifier create() => CycleNotifier();
}

String _$cycleNotifierHash() => r'64684160f1236584dffa0a198c7be2e2a7bbc4ad';

abstract class _$CycleNotifier extends $StreamNotifier<List<Cycle>> {
  Stream<List<Cycle>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Cycle>>, List<Cycle>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Cycle>>, List<Cycle>>,
              AsyncValue<List<Cycle>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
