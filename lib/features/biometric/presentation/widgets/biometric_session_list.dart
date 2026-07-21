import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/presentation/widgets/biometric_session_card.dart';

/// List of recent biometric sessions.
///
/// Fetches sessions from the biometric repository and displays
/// the most recent 10 as [BiometricSessionCard] entries.
class BiometricSessionList extends ConsumerWidget {
  const BiometricSessionList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repoAsync = ref.watch(biometricRepositoryProvider);

    return repoAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          'Failed to load sessions',
          style: TextStyle(color: Colors.red.shade400),
        ),
      ),
      data: (repo) => FutureBuilder(
        future: repo.getAllSessions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final result = snapshot.data;
          if (result == null) {
            return const _EmptyState();
          }

          return result.fold(
            (failure) => Center(
              child: Text(
                'Error: ${failure.userMessage}',
                style: TextStyle(color: Colors.red.shade400),
              ),
            ),
            (sessions) {
              if (sessions.isEmpty) return const _EmptyState();

              // Sort newest first, take last 10
              final sorted = List.of(sessions)
                ..sort((a, b) => b.startTime.compareTo(a.startTime));
              final recent = sorted.take(10).toList();

              return Column(
                children: [
                  for (final session in recent)
                    BiometricSessionCard(session: session),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.monitor_heart_outlined,
                size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'No biometric sessions yet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              'Connect a heart rate monitor and start a timer session.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
