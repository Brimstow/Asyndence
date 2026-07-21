import 'package:asyndence/core/utils/either.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';

/// Repository interface for biometric data operations.
///
/// Abstracts data source (BLE device, Synheart SDK, mock) from domain logic.
/// Implementations handle device communication, local storage, and sync.
abstract class BiometricRepository {
  // ============================================================================
  // Device Connection
  // ============================================================================

  /// Stream of connection status changes.
  Stream<ConnectionStatus> get connectionStatus;

  /// Current connection status.
  ConnectionStatus get currentStatus;

  /// Start scanning for available devices.
  Future<Either<Failure, void>> startScan();

  /// Stop scanning for devices.
  Future<Either<Failure, void>> stopScan();

  /// Connect to a specific device by ID.
  Future<Either<Failure, void>> connect(String deviceId);

  /// Disconnect from current device.
  Future<Either<Failure, void>> disconnect();

  // ============================================================================
  // Data Streaming
  // ============================================================================

  /// Stream of HRV readings from connected device.
  /// Emits new readings as they are calculated from RR intervals.
  Stream<HrvReading> streamHrvReadings();

  /// Start a biometric tracking session.
  /// Links to a timer session ID for correlation.
  Future<Either<Failure, BiometricSession>> startSession(String timerSessionId);

  /// Stop the current biometric tracking session.
  Future<Either<Failure, BiometricSession>> stopSession();

  /// Get the current active session (if any).
  Future<Either<Failure, BiometricSession?>> getCurrentSession();

  // ============================================================================
  // Local Storage
  // ============================================================================

  /// Save an HRV reading to local storage.
  Future<Either<Failure, void>> saveReading(HrvReading reading);

  /// Get HRV readings for a specific session.
  Future<Either<Failure, List<HrvReading>>> getReadingsForSession(
    String sessionId,
  );

  /// Get HRV readings within a date range.
  Future<Either<Failure, List<HrvReading>>> getReadingsByDateRange(
    DateTime start,
    DateTime end,
  );

  /// Get all biometric sessions.
  Future<Either<Failure, List<BiometricSession>>> getAllSessions();

  /// Get a specific session by ID.
  Future<Either<Failure, BiometricSession?>> getSessionById(String id);

  /// Delete data older than the specified date.
  /// Used for retention policy enforcement.
  Future<Either<Failure, int>> deleteDataOlderThan(DateTime cutoffDate);

  /// Delete all biometric data (user-initiated).
  Future<Either<Failure, void>> deleteAllData();

  // ============================================================================
  // Sync Operations
  // ============================================================================

  /// Get readings that need to be synced to server.
  Future<Either<Failure, List<HrvReading>>> getPendingSyncReadings();

  /// Get sessions that need to be synced to server.
  Future<Either<Failure, List<BiometricSession>>> getPendingSyncSessions();

  /// Mark readings as synced.
  Future<Either<Failure, void>> markReadingsAsSynced(List<String> readingIds);

  /// Mark sessions as synced.
  Future<Either<Failure, void>> markSessionsAsSynced(List<String> sessionIds);

  /// Sync pending data to server.
  /// Returns number of items synced.
  Future<Either<Failure, int>> syncPendingData();
}

