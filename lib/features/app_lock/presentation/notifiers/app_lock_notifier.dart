import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_notifier.g.dart';

@riverpod
class AppLockNotifier extends _$AppLockNotifier {
  @override
  Future<bool> build() async => false;
}
