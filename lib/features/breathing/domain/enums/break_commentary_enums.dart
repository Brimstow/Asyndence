/// Pure enums for break voice commentary scheduling.
///
/// Lives in `domain/` because the scheduler in
/// `domain/logic/break_commentary_scheduler.dart` needs these types and
/// domain code MUST NOT import the data layer (Gate 1: dependency direction).
///
/// The phrase content (string lookups) stays in
/// `data/break_commentary_phrases.dart`, which re-exports these enums so
/// existing call sites importing from data still resolve the same symbols.
library;

/// Which break window the commentary belongs to.
enum CommentaryWindow { windDown, rampUp }

/// Voice tone the user has selected for commentary.
enum CommentaryTone { clinical, coach, calm }

/// The three layers of commentary that may fire in a single window.
///
/// - [a] = Open / Re-anchor — fires at phase enter (T = 0). Begins with the
///   universal kickoff motif ("Now... let's wind down." / "Now... let's ramp
///   up.") so the user always knows the phase has flipped, regardless of tone.
/// - [b] = Settle / Re-orient — fires at the midpoint of the silence between A and C.
/// - [c] = Hand-off / Prime — fires so the line ends ~1 s before the boundary.
enum CommentaryLayer { a, b, c }
