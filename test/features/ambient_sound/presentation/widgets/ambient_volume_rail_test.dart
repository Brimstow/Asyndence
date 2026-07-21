import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_providers.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/repositories/ambient_settings_repository.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/noop_ambient_engine.dart';
import 'package:asyndence/features/ambient_sound/presentation/widgets/ambient_volume_rail.dart';

class _InMemoryAmbientRepository implements AmbientSettingsRepository {
  _InMemoryAmbientRepository([AmbientSettings? seed]) : _stored = seed;
  AmbientSettings? _stored;

  @override
  Future<Either<Failure, AmbientSettings>> load() async =>
      Right(_stored ?? AmbientSettings.defaults());

  @override
  Future<Either<Failure, Unit>> save(AmbientSettings settings) async {
    _stored = settings;
    return const Right(unit);
  }
}

Widget _wrap(Widget child, {AmbientSettings? seed}) => ProviderScope(
      overrides: [
        ambientSettingsRepositoryProvider
            .overrideWithValue(_InMemoryAmbientRepository(seed)),
        ambientAudioEngineProvider.overrideWithValue(NoopAmbientEngine()),
      ],
      child: MaterialApp(
        home: Scaffold(body: Center(child: _Initializer(child: child))),
      ),
    );

/// Drives `AmbientNotifier.initialize()` in `initState` so the seeded
/// repository values are loaded into state before the widget under test
/// reads `state.settings`.
class _Initializer extends ConsumerStatefulWidget {
  const _Initializer({required this.child});
  final Widget child;

  @override
  ConsumerState<_Initializer> createState() => _InitializerState();
}

class _InitializerState extends ConsumerState<_Initializer> {
  @override
  void initState() {
    super.initState();
    // Fire-and-forget — pumpAndSettle in tests will await the future.
    // ignore: discarded_futures
    ref.read(ambientNotifierProvider.notifier).initialize();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

void main() {
  group('AmbientVolumeRail', () {
    testWidgets('renders voice channel with percentage label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AmbientVolumeRail(channel: AmbientChannel.voice),
          seed: AmbientSettings.defaults().copyWith(voiceVolume: 0.7),
        ),
      );
      // Let AmbientNotifier.build() resolve.
      await tester.pumpAndSettle();

      expect(find.text('70%'), findsOneWidget);
      // Slider is wrapped in a RotatedBox, so finding by type still works.
      expect(find.byType(Slider), findsOneWidget);
      expect(find.byIcon(Icons.record_voice_over), findsOneWidget);
    });

    testWidgets('renders ambient channel with music icon', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AmbientVolumeRail(channel: AmbientChannel.ambient),
          seed: AmbientSettings.defaults().copyWith(ambientVolume: 0.4),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('40%'), findsOneWidget);
      expect(find.byIcon(Icons.music_note), findsOneWidget);
    });

    testWidgets('shows muted icon when volume is zero', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AmbientVolumeRail(channel: AmbientChannel.ambient),
          seed: AmbientSettings.defaults().copyWith(ambientVolume: 0.0),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0%'), findsOneWidget);
      expect(find.byIcon(Icons.music_off), findsOneWidget);
    });

    testWidgets('tap on icon mutes a non-zero channel', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AmbientVolumeRail(channel: AmbientChannel.ambient),
          seed: AmbientSettings.defaults().copyWith(ambientVolume: 0.6),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('60%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.music_note));
      await tester.pumpAndSettle();

      expect(find.text('0%'), findsOneWidget);
      expect(find.byIcon(Icons.music_off), findsOneWidget);
    });
  });
}
