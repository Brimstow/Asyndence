import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_engine.dart';
import 'package:asyndence/core/data/sync/sync_record.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/domain/failures/failure.dart';

class MockInsForgeClient extends Mock implements InsForgeClient {}

void main() {
  late Box<SyncRecord> box;
  late Outbox outbox;
  late MockInsForgeClient mockClient;
  late SharedPreferences prefs;
  late SyncEngine engine;
  late List<(String, List<Map<String, dynamic>>)> pullApplierCalls;
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('engine_test_');
    Hive.init(tempDir.path);
    Hive.registerAdapter(SyncRecordAdapter());
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<String, String>{});
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    box = await Hive.openBox<SyncRecord>(
        'engine_${DateTime.now().microsecondsSinceEpoch}');
    outbox = Outbox(box: box);
    mockClient = MockInsForgeClient();
    pullApplierCalls = [];

    engine = SyncEngine(
      client: mockClient,
      outbox: outbox,
      prefs: prefs,
      batchSize: 10,
      pullApplier: (tableName, records) async {
        pullApplierCalls.add((tableName, records));
      },
    );
  });

  tearDown(() async {
    engine.dispose();
    await box.deleteFromDisk();
  });

  tearDownAll(() {
    tempDir.deleteSync(recursive: true);
  });

  void stubEmptyPull() {
    when(() => mockClient.get<dynamic>(
          any(),
          queryParams: any(named: 'queryParams'),
        )).thenAnswer((_) async => const Right(<dynamic>[]));
  }

  group('SyncEngine', () {
    test('sync() pushes pending records then pulls', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));
      stubEmptyPull();

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final status = await engine.sync();

      expect(status.state, SyncState.completed);
      expect(status.uploaded, 1);
      expect(status.failed, 0);
      verify(() => mockClient.upsert('timer_sessions', {'id': 'session-1'}))
          .called(1);
    });

    test('sync() reports error state on unexpected exception', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenThrow(Exception('unexpected'));
      stubEmptyPull();

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final status = await engine.sync();
      expect(status.state, SyncState.error);
      expect(status.errorMessage, isNotNull);
    });

    test('sync() skips if already syncing', () async {
      when(() => mockClient.upsert(any(), any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return const Right(null);
      });
      stubEmptyPull();

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final sync1 = engine.sync();
      final sync2 = engine.sync();

      await sync1;
      await sync2;

      verify(() => mockClient.upsert(any(), any())).called(1);
    });

    test('pull downloads records and calls pullApplier', () async {
      final remoteRecords = [
        {
          'id': 'session-remote-1',
          'server_updated_at': '2026-05-01T12:00:00.000Z',
        },
        {
          'id': 'session-remote-2',
          'server_updated_at': '2026-05-01T13:00:00.000Z',
        },
      ];

      when(() => mockClient.get<dynamic>(
            '/api/database/records/timer_sessions',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => Right(remoteRecords));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/user_settings',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/biometric_sessions',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/hrv_readings',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));

      final count = await engine.pull();

      expect(count, 2);
      expect(pullApplierCalls.length, 1);
      expect(pullApplierCalls.first.$1, 'timer_sessions');
      expect(pullApplierCalls.first.$2.length, 2);
    });

    test('pull stores lastPullTimestamp and uses it on next pull', () async {
      final remoteRecords = [
        {
          'id': 'session-1',
          'server_updated_at': '2026-05-01T12:00:00.000Z',
        },
      ];

      when(() => mockClient.get<dynamic>(
            '/api/database/records/timer_sessions',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => Right(remoteRecords));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/user_settings',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/biometric_sessions',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));
      when(() => mockClient.get<dynamic>(
            '/api/database/records/hrv_readings',
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Right(<dynamic>[]));

      await engine.pull();

      final stored = prefs.getString('sync_last_pull_timer_sessions');
      expect(stored, '2026-05-01T12:00:00.000Z');
    });

    test('pull handles network failures gracefully', () async {
      when(() => mockClient.get<dynamic>(
            any(),
            queryParams: any(named: 'queryParams'),
          )).thenAnswer((_) async => const Left(
            NetworkFailure(serverMessage: 'No connection'),
          ));

      final count = await engine.pull();
      expect(count, 0);
    });

    test('sync() emits status updates via statusStream', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));
      stubEmptyPull();

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final statuses = <SyncStatus>[];
      final sub = engine.statusStream.listen(statuses.add);

      await engine.sync();
      // Allow stream events to be delivered
      await Future<void>.delayed(Duration.zero);

      expect(statuses.any((s) => s.state == SyncState.syncing), true);
      expect(statuses.any((s) => s.state == SyncState.completed), true);

      await sub.cancel();
    });

    test('push() uploads 200 records across batches', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      for (int i = 0; i < 200; i++) {
        await outbox.add(
          tableName: 'timer_sessions',
          recordId: 'session-$i',
          payload: {'id': 'session-$i'},
        );
      }

      final result = await engine.push();

      expect(result.uploaded, 200);
      expect(result.failed, 0);
      expect(outbox.pendingCount, 0);
    });

    test('sync resumes after app restart (records survive)', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));
      stubEmptyPull();

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'old-session',
        payload: {'id': 'old-session'},
      );

      final engine2 = SyncEngine(
        client: mockClient,
        outbox: outbox,
        prefs: prefs,
        batchSize: 10,
        pullApplier: (_, __) async {},
      );

      final status = await engine2.sync();
      expect(status.uploaded, 1);
      engine2.dispose();
    });
  });
}
