// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'startup_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(startupState)
const startupStateProvider = StartupStateProvider._();

final class StartupStateProvider
    extends $FunctionalProvider<StartupState, StartupState, StartupState>
    with $Provider<StartupState> {
  const StartupStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startupStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startupStateHash();

  @$internal
  @override
  $ProviderElement<StartupState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StartupState create(Ref ref) {
    return startupState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StartupState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StartupState>(value),
    );
  }
}

String _$startupStateHash() => r'5454510b760483bcb80ca5e60a32d8b5d144ed3d';
