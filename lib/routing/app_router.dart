import 'package:go_router/go_router.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/presentation/widgets/tier_gate.dart';
import 'package:asyndence/features/auth/presentation/pages/sign_in_page.dart';
import 'package:asyndence/features/biometric/presentation/pages/biometric_dashboard_page.dart';
import 'package:asyndence/features/breathing/presentation/pages/breathing_page.dart';
import 'package:asyndence/features/settings/presentation/pages/settings_page.dart';
import 'package:asyndence/features/timer/presentation/pages/analytics_page.dart';
import 'package:asyndence/features/timer/presentation/pages/session_history_page.dart';
import 'package:asyndence/features/timer/presentation/pages/timer_page.dart';

/// Application route configuration.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Free-tier routes
    GoRoute(path: '/', builder: (context, state) => const TimerPage()),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/sign-in',
      builder: (context, state) => const SignInPage(),
    ),

    // Pro-tier routes (gated by TierGate)
    GoRoute(
      path: '/history',
      builder: (context, state) => const TierGate(
        feature: FeatureFlag.sessionHistory,
        child: SessionHistoryPage(),
      ),
    ),
    GoRoute(
      path: '/analytics',
      builder: (context, state) => const TierGate(
        feature: FeatureFlag.analytics,
        child: AnalyticsPage(),
      ),
    ),
    GoRoute(
      path: '/breathing',
      builder: (context, state) => const TierGate(
        feature: FeatureFlag.breathingExercises,
        child: BreathingPage(),
      ),
    ),

    // Bio-tier routes (gated by TierGate)
    GoRoute(
      path: '/biometric',
      builder: (context, state) => const TierGate(
        feature: FeatureFlag.bleWearable,
        child: BiometricDashboardPage(),
      ),
    ),
  ],
);
