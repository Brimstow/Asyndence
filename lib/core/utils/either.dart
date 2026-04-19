/// Re-export fpdart's Either and related types for clean import paths.
///
/// All project code imports Either from here, not directly from fpdart.
/// This allows swapping the implementation without touching every file.
library;

export 'package:fpdart/fpdart.dart' show Either, Left, Right;
