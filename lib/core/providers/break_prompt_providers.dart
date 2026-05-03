import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'break_prompt_providers.g.dart';

/// Tracks how many times the user has dismissed the break breathing prompt
/// today. After 3 dismissals, stop showing the prompt for the rest of the day.
///
/// Lives in core/providers/ to bridge timer and breathing features without
/// cross-feature imports.
@Riverpod(keepAlive: true)
class BreakPromptDismissCount extends _$BreakPromptDismissCount {
  DateTime _lastResetDate = DateTime(0);

  @override
  int build() {
    _maybeResetForNewDay();
    return 0;
  }

  void dismiss() {
    _maybeResetForNewDay();
    state = state + 1;
  }

  void _maybeResetForNewDay() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_lastResetDate != today) {
      _lastResetDate = today;
      state = 0;
    }
  }
}
