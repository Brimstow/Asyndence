import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/data/break_commentary_phrases.dart';

/// Verifies the canonical commentary copy library is exhaustive and parsable.
void main() {
  group('breakCommentaryPhrases', () {
    test('every (window, tone, layer) combination has a phrase', () {
      for (final window in CommentaryWindow.values) {
        for (final tone in CommentaryTone.values) {
          for (final layer in CommentaryLayer.values) {
            final phrase = phraseFor(window, tone, layer);
            expect(phrase, isNotNull,
                reason: 'Missing phrase for $window / $tone / $layer');
            expect(phrase!.text.trim(), isNotEmpty,
                reason: '$window / $tone / $layer text is blank');
            expect(phrase.estimatedSeconds, greaterThan(0),
                reason:
                    '$window / $tone / $layer must have a positive duration');
          }
        }
      }
    });

    test('every phrase fits in ≤ 10 seconds at lengthScale 1.1', () {
      // Acceptance criterion §4.7.3 in the spec. Layer A carries the kickoff
      // motif ("Now... let's wind down." / "Now... let's ramp up.") so its
      // budget is wider than B and C.
      for (final window in CommentaryWindow.values) {
        for (final tone in CommentaryTone.values) {
          for (final layer in CommentaryLayer.values) {
            final phrase = phraseFor(window, tone, layer);
            expect(phrase!.estimatedSeconds, lessThanOrEqualTo(10),
                reason: '$window / $tone / $layer exceeds 10s budget');
          }
        }
      }
    });

    test('Coach is the default and Clinical/Calm round-trip via tone keys', () {
      expect(parseCommentaryTone(null), CommentaryTone.coach);
      expect(parseCommentaryTone('garbage'), CommentaryTone.coach);
      expect(parseCommentaryTone('coach'), CommentaryTone.coach);
      expect(parseCommentaryTone('calm'), CommentaryTone.calm);
      expect(parseCommentaryTone('clinical'), CommentaryTone.clinical);

      for (final tone in CommentaryTone.values) {
        expect(parseCommentaryTone(tonePersistKey(tone)), tone);
      }
    });

    test('motif phrase "Let the exhale lead" appears in every wind-down C', () {
      // Spec §2: motif phrase is the universal hand-off across tones.
      for (final tone in CommentaryTone.values) {
        final phrase = phraseFor(
          CommentaryWindow.windDown,
          tone,
          CommentaryLayer.c,
        );
        expect(phrase!.text.toLowerCase(), contains('exhale lead'),
            reason: 'wind-down C / $tone is missing the motif');
      }
    });

    test('kickoff motif appears in every Layer A across both windows', () {
      // Spec §2.1: "Now... let's wind down." / "Now... let's ramp up." is the
      // universal cold-open. Every Layer A line must begin with it.
      for (final tone in CommentaryTone.values) {
        final wd = phraseFor(
          CommentaryWindow.windDown,
          tone,
          CommentaryLayer.a,
        );
        expect(wd!.text.toLowerCase(), contains("now... let's wind down"),
            reason: 'wind-down A / $tone is missing the kickoff motif');

        final ru = phraseFor(
          CommentaryWindow.rampUp,
          tone,
          CommentaryLayer.a,
        );
        expect(ru!.text.toLowerCase(), contains("now... let's ramp up"),
            reason: 'ramp-up A / $tone is missing the kickoff motif');
      }
    });
  });
}
