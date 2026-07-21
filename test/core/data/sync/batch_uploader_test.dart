import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/sync/batch_uploader.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_record.dart';
import 'package:asyndence/core/domain/failures/failure.dart';

class MockInsForgeClient extends Mock implements InsForgeClient {}

void main() {
  late Box<SyncRecord> box;
  late Outbox outbox;
  late MockInsForgeClient mockClient;
  late BatchUploader uploader;
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('batch_test_');
    Hive.init(tempDir.path);
    Hive.registerAdapter(SyncRecordAdapter());
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() async {
    box = await Hive.openBox<SyncRecord>(
        'batch_${DateTime.now().microsecondsSinceEpoch}');
    outbox = Outbox(box: box);
    mockClient = MockInsForgeClient();
    uploader = BatchUploader(
      client: mockClient,
      outbox: outbox,
      batchSize: 3,
    );
  });

  tearDown(() async {
    await box.deleteFromDisk();
  });

  tearDownAll(() {
    tempDir.deleteSync(recursive: true);
  });

  group('BatchUploader', () {
    test('uploadAll() returns zero counts when outbox is empty', () async {
      final result = await uploader.uploadAll();

      expect(result.uploaded, 0);
      expect(result.failed, 0);
      expect(result.total, 0);
      expect(result.allSucceeded, true);
    });

    test('uploadAll() uploads all pending records successfully', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-2',
        payload: {'id': 'session-2'},
      );

      final result = await uploader.uploadAll();

      expect(result.uploaded, 2);
      expect(result.failed, 0);
      expect(result.total, 2);
      expect(result.allSucceeded, true);
      expect(outbox.pendingCount, 0);
    });

    test('uploadAll() marks failed records with incremented retryCount',
        () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Left(
                NetworkFailure(serverMessage: 'Server error'),
              ));

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final result = await uploader.uploadAll();

      expect(result.uploaded, 0);
      expect(result.failed, 1);
      expect(result.hasFailures, true);

      final record = box.values.first;
      expect(record.isFailed, true);
      expect(record.retryCount, 1);
    });

    test('uploadAll() processes records in batches of configured size',
        () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      for (int i = 0; i < 5; i++) {
        await outbox.add(
          tableName: 'timer_sessions',
          recordId: 'session-$i',
          payload: {'id': 'session-$i'},
        );
      }

      final result = await uploader.uploadAll();

      expect(result.uploaded, 5);
      expect(result.total, 5);
      verify(() => mockClient.upsert(any(), any())).called(5);
    });

    test('uploadAll() stops early when entire batch fails (network down)',
        () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Left(
                NetworkFailure(serverMessage: 'No internet'),
              ));

      for (int i = 0; i < 5; i++) {
        await outbox.add(
          tableName: 'timer_sessions',
          recordId: 'session-$i',
          payload: {'id': 'session-$i'},
        );
      }

      final result = await uploader.uploadAll();

      expect(result.uploaded, 0);
      expect(result.failed, 3);
      verify(() => mockClient.upsert(any(), any())).called(3);
    });

    test('uploadAll() calls upsert with correct table and payload', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      await outbox.add(
        tableName: 'hrv_readings',
        recordId: 'reading-1',
        payload: {'id': 'reading-1', 'rmssd': 45.2},
      );

      await uploader.uploadAll();

      verify(() => mockClient.upsert(
            'hrv_readings',
            {'id': 'reading-1', 'rmssd': 45.2},
          )).called(1);
    });

    test('uploadAll() reports progress via callback', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-2',
        payload: {'id': 'session-2'},
      );

      final progressCalls = <(int, int)>[];
      await uploader.uploadAll(
        onProgress: (uploaded, total) => progressCalls.add((uploaded, total)),
      );

      expect(progressCalls.isNotEmpty, true);
      expect(progressCalls.last, (2, 2));
    });

    test('uploadAll() includes retryable records', () async {
      when(() => mockClient.upsert(any(), any()))
          .thenAnswer((_) async => const Right(null));

      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      record.status = 'failed';
      record.retryCount = 1;
      record.lastAttempt = DateTime.now().subtract(const Duration(seconds: 10));
      await record.save();

      expect(outbox.getPending().length, 0);

      final result = await uploader.uploadAll();
      expect(result.uploaded, 1);
    });
  });
}
