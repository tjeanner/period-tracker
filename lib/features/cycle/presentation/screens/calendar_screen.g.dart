// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(_DisplayedMonth)
final _displayedMonthProvider = _DisplayedMonthProvider._();

final class _DisplayedMonthProvider
    extends $NotifierProvider<_DisplayedMonth, DateTime> {
  _DisplayedMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_displayedMonthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_displayedMonthHash();

  @$internal
  @override
  _DisplayedMonth create() => _DisplayedMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$_displayedMonthHash() => r'68d984eb071f163dcfe8d2df0af5c2517474b90b';

abstract class _$DisplayedMonth extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
