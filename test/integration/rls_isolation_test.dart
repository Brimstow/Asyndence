/// Integration test: Verifies Row-Level Security (RLS) isolation on InsForge.
///
/// Creates two test users, inserts data as user A, and confirms user B
/// cannot see user A's data. This validates that `auth.uid() = user_id`
/// policies on timer_sessions are enforced at the database level.
///
/// Run with:
///   flutter test test/integration/rls_isolation_test.dart --tags integration
///
/// Requires network access to the deployed InsForge instance.
@Tags(['integration'])
library;

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_test/flutter_test.dart';

// ── InsForge project config (public, RLS-gated) ──
const _baseUrl = 'https://vm45sc7k.us-west.insforge.app';
const _anonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3OC0xMjM0LTU2NzgtOTBhYi1jZGVmMTIzNDU2NzgiLCJlbWFpbCI6ImFub25AaW5zZm9yZ2UuY29tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc4ODMyMzV9.T2QQtRLbKx7HmMyyZ0zdx73IKd2eGR5976i8MVPVvTA';

void main() {
  late http.Client client;
  late _TestUser userA;
  late _TestUser userB;

  // Unique emails per run to avoid 409 conflicts.
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final emailA = 'rls_test_a_$stamp@asyndence-test.local';
  final emailB = 'rls_test_b_$stamp@asyndence-test.local';
  const password = 'TestPass123!';

  setUpAll(() async {
    client = http.Client();

    // Sign up both test users.
    userA = await _signUp(client, emailA, password, 'User A');
    userB = await _signUp(client, emailB, password, 'User B');
  });

  tearDownAll(() async {
    // Clean up: delete test records for both users.
    await _deleteUserRecords(client, userA, 'timer_sessions');
    await _deleteUserRecords(client, userB, 'timer_sessions');
    client.close();
  });

  group('RLS isolation on timer_sessions', () {
    late String sessionIdA;

    test('user A can insert their own timer session', () async {
      sessionIdA = _uuid();
      final response = await _post(
        client,
        '/api/database/records/timer_sessions',
        token: userA.accessToken,
        body: {
          'id': sessionIdA,
          'user_id': userA.userId,
          'start_time': DateTime.now()
              .subtract(const Duration(hours: 1))
              .toUtc()
              .toIso8601String(),
          'end_time': DateTime.now().toUtc().toIso8601String(),
          'focus_duration_seconds': 1500,
          'break_duration_seconds': 300,
          'completed_cycles': 1,
          'outcome': 'completed',
        },
      );

      expect(response.statusCode, inInclusiveRange(200, 299),
          reason: 'Insert as user A should succeed. Body: ${response.body}');
    });

    test('user A can read their own session', () async {
      final response = await _get(
        client,
        '/api/database/records/timer_sessions',
        token: userA.accessToken,
      );

      expect(response.statusCode, 200);
      final records = jsonDecode(response.body) as List;
      expect(records, isNotEmpty, reason: 'User A should see their session');

      final ids = records.map((r) => r['id']).toList();
      expect(ids, contains(sessionIdA));
    });

    test('user B CANNOT read user A\'s session (RLS isolation)', () async {
      final response = await _get(
        client,
        '/api/database/records/timer_sessions',
        token: userB.accessToken,
      );

      expect(response.statusCode, 200);
      final records = jsonDecode(response.body) as List;

      // User B has no sessions yet — should see empty list.
      expect(records, isEmpty,
          reason: 'User B must NOT see user A\'s sessions (RLS violation!)');
    });

    test('user B can insert their own session', () async {
      final sessionIdB = _uuid();
      final response = await _post(
        client,
        '/api/database/records/timer_sessions',
        token: userB.accessToken,
        body: {
          'id': sessionIdB,
          'user_id': userB.userId,
          'start_time': DateTime.now()
              .subtract(const Duration(minutes: 30))
              .toUtc()
              .toIso8601String(),
          'end_time': DateTime.now().toUtc().toIso8601String(),
          'focus_duration_seconds': 900,
          'break_duration_seconds': 180,
          'completed_cycles': 1,
          'outcome': 'completed',
        },
      );

      expect(response.statusCode, inInclusiveRange(200, 299),
          reason: 'Insert as user B should succeed. Body: ${response.body}');
    });

    test('user B sees only their own session (not user A\'s)', () async {
      final response = await _get(
        client,
        '/api/database/records/timer_sessions',
        token: userB.accessToken,
      );

      expect(response.statusCode, 200);
      final records = jsonDecode(response.body) as List;
      expect(records.length, 1, reason: 'User B should see exactly 1 session');

      final userIds = records.map((r) => r['user_id']).toSet();
      expect(userIds, {userB.userId},
          reason: 'All visible records must belong to user B');
    });

    test('user A still sees only their own session', () async {
      final response = await _get(
        client,
        '/api/database/records/timer_sessions',
        token: userA.accessToken,
      );

      expect(response.statusCode, 200);
      final records = jsonDecode(response.body) as List;
      expect(records.length, 1, reason: 'User A should see exactly 1 session');

      final userIds = records.map((r) => r['user_id']).toSet();
      expect(userIds, {userA.userId},
          reason: 'All visible records must belong to user A');
    });

    test('user B cannot insert a session with user A\'s user_id', () async {
      final response = await _post(
        client,
        '/api/database/records/timer_sessions',
        token: userB.accessToken,
        body: {
          'id': _uuid(),
          'user_id': userA.userId, // Attempting to impersonate user A
          'start_time': DateTime.now().toUtc().toIso8601String(),
          'focus_duration_seconds': 900,
          'break_duration_seconds': 180,
          'completed_cycles': 0,
          'outcome': 'abandoned',
        },
      );

      // RLS INSERT policy: auth.uid() = user_id — should reject.
      expect(response.statusCode, isNot(inInclusiveRange(200, 299)),
          reason: 'User B must NOT insert with user A\'s user_id');
    });
  });
}

// ── Helpers ──────────────────────────────────────────────────────────────

class _TestUser {
  const _TestUser({
    required this.userId,
    required this.accessToken,
    required this.email,
  });

  final String userId;
  final String accessToken;
  final String email;
}

/// Sign up a new user and return their credentials.
Future<_TestUser> _signUp(
  http.Client client,
  String email,
  String password,
  String name,
) async {
  // Sign up
  final signUpResponse = await _post(
    client,
    '/api/auth/users',
    body: {'email': email, 'password': password, 'name': name},
  );

  if (signUpResponse.statusCode < 200 || signUpResponse.statusCode >= 300) {
    throw StateError(
      'Sign-up failed for $email: ${signUpResponse.statusCode} ${signUpResponse.body}',
    );
  }

  // Sign in to get JWT
  final signInResponse = await _post(
    client,
    '/api/auth/sessions',
    body: {'email': email, 'password': password},
  );

  if (signInResponse.statusCode != 200) {
    throw StateError(
      'Sign-in failed for $email: ${signInResponse.statusCode} ${signInResponse.body}',
    );
  }

  final data = jsonDecode(signInResponse.body) as Map<String, dynamic>;
  // InsForge returns camelCase keys: accessToken, user.id
  final accessToken = data['accessToken'] as String?;
  if (accessToken == null) {
    throw StateError(
      'No accessToken in sign-in response for $email. Body: ${signInResponse.body}',
    );
  }

  final user = data['user'] as Map<String, dynamic>;

  return _TestUser(
    userId: user['id'] as String,
    accessToken: accessToken,
    email: email,
  );
}

Future<http.Response> _post(
  http.Client client,
  String path, {
  String? token,
  required Map<String, dynamic> body,
}) async {
  final uri = Uri.parse('$_baseUrl$path');
  final headers = <String, String>{
    'Content-Type': 'application/json',
    'apikey': _anonKey,
    if (token != null) 'Authorization': 'Bearer $token',
  };
  return client.post(uri, headers: headers, body: jsonEncode(body));
}

Future<http.Response> _get(
  http.Client client,
  String path, {
  required String token,
}) async {
  final uri = Uri.parse('$_baseUrl$path');
  final headers = <String, String>{
    'Content-Type': 'application/json',
    'apikey': _anonKey,
    'Authorization': 'Bearer $token',
  };
  return client.get(uri, headers: headers);
}

Future<void> _deleteUserRecords(
  http.Client client,
  _TestUser user,
  String table,
) async {
  final uri = Uri.parse('$_baseUrl/api/database/records/$table');
  final headers = <String, String>{
    'Content-Type': 'application/json',
    'apikey': _anonKey,
    'Authorization': 'Bearer ${user.accessToken}',
  };
  // DELETE with user's own token — RLS ensures only their records are deleted.
  await client.delete(uri, headers: headers);
}

/// Simple v4-like UUID generator (no crypto dependency).
/// Produces valid 8-4-4-4-12 hex format required by Postgres uuid type.
String _uuid() {
  final now = DateTime.now().microsecondsSinceEpoch;
  final hex = now.toRadixString(16).padLeft(16, '0');
  // Use last 16 hex chars and a counter to ensure uniqueness.
  _uuidCounter++;
  final counter = _uuidCounter.toRadixString(16).padLeft(12, '0');
  return '${hex.substring(hex.length - 8)}-'
      '${counter.substring(0, 4)}-'
      '4${hex.substring(hex.length - 11, hex.length - 8)}-'
      '8${counter.substring(4, 7)}-'
      '${counter.substring(0, 12)}';
}

int _uuidCounter = 0;
