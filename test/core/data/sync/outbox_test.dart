import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_record.dart';

void main() {
  late Box<SyncRecord> box;
  late Outbox outbox;
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('outbox_test_');
    Hive.init(tempDir.path);
    Hive.registerAdapter(SyncRecordAdapter());
  });

  setUp(() async {
    box = await Hive.openBox<SyncRecord>(
        'outbox_${DateTime.now().microsecondsSinceEpoch}');
    outbox = Outbox(box: box);
  });

  tearDown(() async {
    await box.deleteFromDisk();
  });

  tearDownAll(() {
    tempDir.deleteSync(recursive: true);
  });

  group('Outbox', () {
    test('add() enqueues a record with pending status', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1', 'focus': 1500},
      );

      expect(outbox.totalCount, 1);
      expect(outbox.pendingCount, 1);

      final pending = outbox.getPending();
      expect(pending.length, 1);
      expect(pending.first.tableName, 'timer_sessions');
      expect(pending.first.recordId, 'session-1');
      expect(pending.first.isPending, true);

      final payload = jsonDecode(pending.first.payload) as Map<String, dynamic>;
      expect(payload['id'], 'session-1');
      expect(payload['focus'], 1500);
    });

    test('getPending() returns records in FIFO order', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'first',
        payload: {'order': 1},
      );
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'second',
        payload: {'order': 2},
      );
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'third',
        payload: {'order': 3},
      );

      final pending = outbox.getPending();
      expect(pending.length, 3);
      expect(pending[0].recordId, 'first');
      expect(pending[1].recordId, 'second');
      expect(pending[2].recordId, 'third');
    });

    test('markUploaded() changes status and excludes from pending', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final records = outbox.getPending();
      await outbox.markUploaded(records.first.id);

      expect(outbox.getPending().length, 0);
      expect(outbox.pendingCount, 0);
      expect(outbox.totalCount, 1);
    });

    test('markFailed() increments retryCount and sets lastAttempt', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      await outbox.markFailed(record.id);

      final updated = box.get(record.id)!;
      expect(updated.isFailed, true);
      expect(updated.retryCount, 1);
      expect(updated.lastAttempt, isNotNull);
    });

    test('getRetryable() returns failed records eligible for retry', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      record.status = 'failed';
      record.retryCount = 1;
      record.lastAttempt = DateTime.now().subtract(const Duration(seconds: 5));
      await record.save();

      final retryable = outbox.getRetryable();
      expect(retryable.length, 1);
      expect(retryable.first.recordId, 'session-1');
    });

    test('getRetryable() excludes records still in backoff period', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      record.status = 'failed';
      record.retryCount = 0;
      record.lastAttempt = DateTime.now();
      await record.save();

      final retryable = outbox.getRetryable();
      expect(retryable.length, 0);
    });

    test('getRetryable() excludes records exceeding max retries', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      record.status = 'failed';
      record.retryCount = 3;
      record.lastAttempt = DateTime.now().subtract(const Duration(seconds: 60));
      await record.save();

      final retryable = outbox.getRetryable();
      expect(retryable.length, 0);
    });

    test('purgeUploaded() removes uploaded records from the box', () async {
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

      final records = outbox.getPending();
      await outbox.markUploaded(records.first.id);

      expect(outbox.totalCount, 2);
      await outbox.purgeUploaded();
      expect(outbox.totalCount, 1);
    });

    test('clear() removes all records', () async {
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

      expect(outbox.totalCount, 2);
      await outbox.clear();
      expect(outbox.totalCount, 0);
    });

    test('resetToPending() changes failed record back to pending', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final record = outbox.getPending().first;
      await outbox.markFailed(record.id);
      expect(outbox.getPending().length, 0);

      await outbox.resetToPending(record.id);
      expect(outbox.getPending().length, 1);
    });

    test('records persist across Outbox instances', () async {
      await outbox.add(
        tableName: 'timer_sessions',
        recordId: 'session-1',
        payload: {'id': 'session-1'},
      );

      final outbox2 = Outbox(box: box);
      expect(outbox2.pendingCount, 1);
      expect(outbox2.getPending().first.recordId, 'session-1');
    });
  });
}
