import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/domain/repositories/timer_session_repository.dart';

class MockTimerSessionRepository extends Mock
    implements TimerSessionRepository {}

class FakeTimerSession extends Fake implements TimerSession {}

void main() {
  late ProviderContainer container;
  late MockTimerSessionRepository mockRepo;

  setUpAll(() {
    registerFallbackValue(FakeTimerSession());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    mockRepo = MockTimerSessionRepository();

    // Default: save succeeds, getById returns session, getAll returns empty
    when(() => mockRepo.save(any())).thenAnswer(
        (inv) async => Right(inv.positionalArguments[0] as TimerSession));
    when(() => mockRepo.getById(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => mockRepo.getAll())
        .thenAnswer((_) async => const Right(<TimerSession>[]));

    container = ProviderContainer(
      overrides: [
        timerSessionRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  /// Pump the event loop to allow fire-and-forget futures to complete.
  Future<void> pumpEventLoop() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  group('TimerNotifier session recording', () {
    test('start() creates a new session via repository', () async {
      final notifier = container.read(timerNotifierProvider.notifier);
      notifier.start();

      await pumpEventLoop();

      final captured = verify(() => mockRepo.save(captureAny())).captured;
      expect(captured, hasLength(1));
      final session = captured.last as TimerSession;
      expect(session.outcome, SessionOutcome.inProgress);
      expect(session.completedCycles, 0);
    });

    test('start() does not create duplicate session on second call', () async {
      final notifier = container.read(timerNotifierProvider.notifier);
      notifier.start();
      await pumpEventLoop();

      // Pause and resume — should not create a new session.
      notifier.pause();
      notifier.resume();
      await pumpEventLoop();

      // save called once for initial creation only
      // (resume does not call start again)
      verify(() => mockRepo.save(any())).called(1);
    });

    test('reset() from active state finalizes as abandoned', () async {
      final notifier = container.read(timerNotifierProvider.notifier);
      notifier.start();
      await pumpEventLoop();

      // Capture the session id from the save call
      final created = verify(() => mockRepo.save(captureAny())).captured.last
          as TimerSession;

      // Set up getById to return the created session
      when(() => mockRepo.getById(created.id))
          .thenAnswer((_) async => Right(created));

      notifier.reset();
      await pumpEventLoop();

      // Verify the finalized session has abandoned outcome
      final finalized = verify(() => mockRepo.save(captureAny())).captured.last
          as TimerSession;
      expect(finalized.outcome, SessionOutcome.abandoned);
      expect(finalized.endTime, isNotNull);
    });

    test('timer continues working when repository throws', () async {
      // Make all repo operations throw
      when(() => mockRepo.save(any())).thenThrow(Exception('disk error'));

      final notifier = container.read(timerNotifierProvider.notifier);

      // Should not throw — fire-and-forget catches errors
      notifier.start();
      await pumpEventLoop();

      // Timer state should still be focusing despite repo failure
      final state = container.read(timerNotifierProvider);
      expect(state.status, TimerStatus.focusing);
    });

    test('reset() clears current session id for fresh start', () async {
      final notifier = container.read(timerNotifierProvider.notifier);
      notifier.start();
      await pumpEventLoop();

      final firstSession = verify(() => mockRepo.save(captureAny()))
          .captured
          .last as TimerSession;

      when(() => mockRepo.getById(firstSession.id))
          .thenAnswer((_) async => Right(firstSession));

      notifier.reset();
      await pumpEventLoop();

      // Start again — should create a new session
      notifier.start();
      await pumpEventLoop();

      final secondSession = verify(() => mockRepo.save(captureAny()))
          .captured
          .last as TimerSession;

      // New session should have a different id
      expect(secondSession.id, isNot(equals(firstSession.id)));
    });

    test('recording failures are logged via debugPrint', () async {
      when(() => mockRepo.save(any())).thenThrow(Exception('disk error'));

      final logs = <String>[];
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) logs.add(message);
      };

      final notifier = container.read(timerNotifierProvider.notifier);
      notifier.start();
      await pumpEventLoop();

      // Restore default
      debugPrint = debugPrintThrottled;

      expect(logs.any((l) => l.contains('failed to save session')), isTrue);
    });
  });
}
