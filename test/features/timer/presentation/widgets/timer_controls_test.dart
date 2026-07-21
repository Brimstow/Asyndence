import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/presentation/widgets/timer_controls.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(body: Center(child: child)),
  );

  group('TimerControls', () {
    testWidgets('idle shows Start button only', (tester) async {
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.idle,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Resume'), findsNothing);
    });

    testWidgets('focusing shows Pause button', (tester) async {
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.focusing,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Start'), findsNothing);
    });

    testWidgets('paused shows Resume button', (tester) async {
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.paused,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      expect(find.text('Resume'), findsOneWidget);
    });

    testWidgets('completed shows Start Next button', (tester) async {
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.completed,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      expect(find.text('Start Next'), findsOneWidget);
    });

    testWidgets('Start button calls onStart', (tester) async {
      var called = false;
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.idle,
            onStart: () => called = true,
            onPause: () {},
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      expect(called, true);
    });

    testWidgets('Pause button calls onPause', (tester) async {
      var called = false;
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.focusing,
            onStart: () {},
            onPause: () => called = true,
            onResume: () {},
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      await tester.tap(find.text('Pause'));
      expect(called, true);
    });

    testWidgets('Resume button calls onResume', (tester) async {
      var called = false;
      await tester.pumpWidget(
        wrap(
          TimerControls(
            status: TimerStatus.paused,
            onStart: () {},
            onPause: () {},
            onResume: () => called = true,
            onSkip: () {},
            onReset: () {},
          ),
        ),
      );
      await tester.tap(find.text('Resume'));
      expect(called, true);
    });
  });
}
