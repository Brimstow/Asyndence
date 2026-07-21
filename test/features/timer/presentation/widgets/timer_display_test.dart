import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/presentation/widgets/timer_display.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(body: Center(child: child)),
  );

  group('TimerDisplay', () {
    testWidgets('renders 90:00 for 5400 seconds', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TimerDisplay(
            remainingSeconds: 5400,
            totalSeconds: 5400,
            status: TimerStatus.idle,
          ),
        ),
      );
      expect(find.text('90:00'), findsOneWidget);
    });

    testWidgets('renders 01:30 for 90 seconds', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TimerDisplay(
            remainingSeconds: 90,
            totalSeconds: 5400,
            status: TimerStatus.focusing,
          ),
        ),
      );
      expect(find.text('01:30'), findsOneWidget);
    });

    testWidgets('renders 00:00 for 0 seconds', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TimerDisplay(
            remainingSeconds: 0,
            totalSeconds: 5400,
            status: TimerStatus.completed,
          ),
        ),
      );
      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets('renders 00:01 for 1 second', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TimerDisplay(
            remainingSeconds: 1,
            totalSeconds: 60,
            status: TimerStatus.focusing,
          ),
        ),
      );
      expect(find.text('00:01'), findsOneWidget);
    });
  });
}
