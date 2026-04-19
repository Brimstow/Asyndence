import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'package:pulse/features/biometric/presentation/pages/biometric_debug_page.dart';
import 'package:pulse/features/settings/presentation/pages/settings_page.dart';
import 'package:pulse/features/timer/presentation/pages/timer_page.dart';

/// Application route configuration.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const TimerPage()),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    if (kDebugMode)
      GoRoute(
        path: '/biometric',
        builder: (context, state) => const BiometricDebugPage(),
      ),
  ],
);
