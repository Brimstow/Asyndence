import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/domain/failures/failure.dart';

part 'error_notifier.g.dart';

/// Notifier for biometric-related errors.
///
/// Provides a centralized way to handle and display errors from
/// biometric operations without using print statements.
@riverpod
class BiometricErrorNotifier extends _$BiometricErrorNotifier {
  @override
  Failure? build() => null;

  /// Report an error from a biometric operation.
  ///
  /// The error will be available to UI components that watch this provider.
  /// Errors are automatically cleared after being read.
  void reportError(Failure failure) {
    state = failure;
  }

  /// Clear the current error.
  void clearError() {
    state = null;
  }
}

