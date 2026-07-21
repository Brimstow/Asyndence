import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/features/timer/data/timer_session_repository_impl.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

class MockLocalTimerSessionDatasource extends Mock
    implements LocalTimerSessionDatasource {}

class FakeTimerSession extends Fake implements TimerSession {}

void main() {
  late MockLocalTimerSessionDatasource mockDatasource;
  late TimerSessionRepositoryImpl repository;

  final now = DateTime(2025, 5, 1, 10, 30);

  final testSession = TimerSession(
    id: 'test-id',
    startTime: now,
    endTime: now.add(const Duration(minutes: 90)),
    focusDurationSeconds: 5400,
    breakDurationSeconds: 1200,
    completedCycles: 3,
    outcome: SessionOutcome.completed,
    createdAt: now,
    updatedAt: now,
  );

  setUpAll(() {
    registerFallbackValue(FakeTimerSession());
  });

  setUp(() {
    mockDatasource = MockLocalTimerSessionDatasource();
    repository = TimerSessionRepositoryImpl(mockDatasource);
  });

  group('save', () {
    test('returns Right with session on success', () async {
      when(() => mockDatasource.saveSession(any())).thenAnswer((_) async {});

      final result = await repository.save(testSession);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session.id, 'test-id'),
      );
      verify(() => mockDatasource.saveSession(testSession)).called(1);
    });

    test('returns Left with DatabaseFailure on exception', () async {
      when(() => mockDatasource.saveSession(any()))
          .thenThrow(Exception('disk full'));

      final result = await repository.save(testSession);

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure.userMessage, contains('disk full')),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getById', () {
    test('returns Right with session when found', () async {
      when(() => mockDatasource.getSession('test-id'))
          .thenAnswer((_) async => testSession);

      final result = await repository.getById('test-id');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session?.id, 'test-id'),
      );
    });

    test('returns Right(null) when not found', () async {
      when(() => mockDatasource.getSession('missing'))
          .thenAnswer((_) async => null);

      final result = await repository.getById('missing');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session, isNull),
      );
    });

    test('returns Left on exception', () async {
      when(() => mockDatasource.getSession(any()))
          .thenThrow(Exception('read error'));

      final result = await repository.getById('any');

      expect(result.isLeft(), isTrue);
    });
  });

  group('getAll', () {
    test('returns Right with session list on success', () async {
      when(() => mockDatasource.getAllSessions())
          .thenAnswer((_) async => [testSession]);

      final result = await repository.getAll();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (sessions) => expect(sessions.length, 1),
      );
    });

    test('returns Left on exception', () async {
      when(() => mockDatasource.getAllSessions())
          .thenThrow(Exception('corrupt'));

      final result = await repository.getAll();

      expect(result.isLeft(), isTrue);
    });
  });

  group('getInDateRange', () {
    test('returns Right with filtered sessions on success', () async {
      final start = DateTime(2025, 5, 1);
      final end = DateTime(2025, 5, 2);

      when(() => mockDatasource.getSessionsInRange(
            start: start,
            end: end,
          )).thenAnswer((_) async => [testSession]);

      final result = await repository.getInDateRange(start, end);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (sessions) => expect(sessions.length, 1),
      );
    });

    test('returns Left on exception', () async {
      when(() => mockDatasource.getSessionsInRange(
            start: any(named: 'start'),
            end: any(named: 'end'),
          )).thenThrow(Exception('range error'));

      final result = await repository.getInDateRange(
        DateTime(2025, 1, 1),
        DateTime(2025, 12, 31),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('delete', () {
    test('returns Right on success', () async {
      when(() => mockDatasource.deleteSession('test-id'))
          .thenAnswer((_) async {});

      final result = await repository.delete('test-id');

      expect(result.isRight(), isTrue);
      verify(() => mockDatasource.deleteSession('test-id')).called(1);
    });

    test('returns Left on exception', () async {
      when(() => mockDatasource.deleteSession(any()))
          .thenThrow(Exception('delete error'));

      final result = await repository.delete('any');

      expect(result.isLeft(), isTrue);
    });
  });

  group('deleteAll', () {
    test('returns Right on success', () async {
      when(() => mockDatasource.clearAll()).thenAnswer((_) async {});

      final result = await repository.deleteAll();

      expect(result.isRight(), isTrue);
      verify(() => mockDatasource.clearAll()).called(1);
    });

    test('returns Left on exception', () async {
      when(() => mockDatasource.clearAll()).thenThrow(Exception('clear error'));

      final result = await repository.deleteAll();

      expect(result.isLeft(), isTrue);
    });
  });
}
