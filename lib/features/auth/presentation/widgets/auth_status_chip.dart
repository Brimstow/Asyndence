import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/auth/application/auth_notifier.dart';
import 'package:asyndence/features/auth/application/auth_providers.dart';

/// Compact authentication status indicator for the timer page nav.
///
/// Shows "Sign In" button when unauthenticated, or user email
/// with a sign-out menu when authenticated.
class AuthStatusChip extends ConsumerWidget {
  const AuthStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return TextButton.icon(
        onPressed: () => context.go('/sign-in'),
        icon: const Icon(Icons.person_outline_rounded, size: 18),
        label: const Text('Sign In'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.onSurfaceDim,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      );
    }

    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'sign_out') {
          await ref.read(authNotifierProvider.notifier).signOut();
        }
      },
      offset: const Offset(0, 40),
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Text(
            user.email,
            style: const TextStyle(color: AppColors.onSurface),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'sign_out',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
              SizedBox(width: 8),
              Text('Sign Out'),
            ],
          ),
        ),
      ],
      child: Chip(
        avatar: const Icon(Icons.person_rounded, size: 16),
        label: Text(
          user.displayName ?? user.email.split('@').first,
          style: const TextStyle(fontSize: 12),
        ),
        side: const BorderSide(color: AppColors.breakPrimary, width: 0.5),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
