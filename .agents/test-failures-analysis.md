# Test Failures Analysis & Fixes

## Summary
10 test failures out of 204 tests (95% pass rate)
- 9 failures in `health_platform_service_test.dart` - Mock injection issue
- 1 failure in `device_connection_button_test.dart` - Color assertion issue

---

## Issue 1: Health Platform Service Tests (9 failures)

### Root Cause
The test creates a `MockHealth` instance but never injects it into the `HealthPlatformService`. The service uses its own real `Health()` instance instead of the mock.

**Problem Code:**
```dart
setUp(() {
  mockHealth = MockHealth();
  service = HealthPlatformService(); // ❌ Not using mockHealth!
});
```

**Service Constructor:**
```dart
HealthPlatformService({
  Health? health,
  this.pollingInterval = const Duration(seconds: 5),
}) : _health = health ?? Health(); // Uses real Health() if not provided
```

### Why Tests Fail

1. **Permission Test Failure:**
   - Mock is configured but never used
   - Service calls real `Health().requestAuthorization()`
   - Real Health API returns false (no actual device permissions)
   - Expected: true, Actual: false

2. **Polling Test Failures:**
   - Tests don't call `requestPermissions()` before `startPolling()`
   - Service checks `_isAuthorized` flag (line 92-95)
   - Throws: "Health data access not authorized. Call requestPermissions() first."

### Fix Strategy

**Option 1: Inject Mock (Recommended)**
```dart
setUp(() {
  mockHealth = MockHealth();
  service = HealthPlatformService(health: mockHealth); // ✅ Inject mock
});
```

**Option 2: Add Permission Setup**
```dart
test('isPolling returns true after startPolling', () async {
  // Arrange - Grant permissions first
  when(() => mockHealth.requestAuthorization(any(), permissions: any(named: 'permissions')))
    .thenAnswer((_) async => true);
  await service.requestPermissions();
  
  // Act
  await service.startPolling();
  
  // Assert
  expect(service.isPolling, isTrue);
});
```

**Recommended: Combine Both**
- Inject mock in setUp
- Add permission setup in tests that need polling

---

## Issue 2: Device Connection Button Test (1 failure)

### Root Cause
Test expects `Chip.side?.color` to be `Colors.green` for connected state, but widget implementation uses a different color property or value.

**Test Code:**
```dart
test('status chip shows correct color for each state', () async {
  // ... setup for connected state ...
  final connectedChip = tester.widget<Chip>(find.byType(Chip));
  expect(connectedChip.side?.color, Colors.green); // ❌ Fails
});
```

**Error:**
```
Expected: MaterialColor(primary: Color(0.298, 0.686, 0.314)) [Green]
Actual: MaterialColor(primary: Color(0.620, 0.620, 0.620)) [Grey]
```

### Possible Causes

1. **Widget uses backgroundColor instead of side.color**
2. **Connected state not properly set in test provider**
3. **Widget color logic doesn't match test expectations**

### Investigation Needed

Need to check the actual widget implementation to see which color property is used:

```dart
// Check DeviceConnectionButton widget
Chip(
  backgroundColor: _getStatusColor(status), // Option 1
  side: BorderSide(color: _getStatusColor(status)), // Option 2
  // ...
)
```

---

## Detailed Fix Implementation

### Fix 1: Health Platform Service Tests

**File:** `test/features/biometric/data/datasources/health_platform_service_test.dart`

**Changes Required:**

1. **Update setUp to inject mock:**
```dart
setUp(() {
  mockHealth = MockHealth();
  service = HealthPlatformService(health: mockHealth); // ✅ Inject mock
});
```

2. **Add permission setup helper:**
```dart
Future<void> setupPermissions() async {
  when(
    () => mockHealth.requestAuthorization(
      any(),
      permissions: any(named: 'permissions'),
    ),
  ).thenAnswer((_) async => true);
  await service.requestPermissions();
}
```

3. **Update polling tests:**
```dart
test('isPolling returns true after startPolling', () async {
  // Arrange
  await setupPermissions(); // ✅ Grant permissions first
  
  // Act
  await service.startPolling();
  
  // Assert
  expect(service.isPolling, isTrue);
  
  // Cleanup
  await service.stopPolling();
});
```

4. **Mock Health data queries:**
```dart
test('hrvStream emits readings when polling is active', () async {
  // Arrange
  await setupPermissions();
  
  // Mock health data query
  when(() => mockHealth.getHealthDataFromTypes(
    any(),
    any(),
    any(),
  )).thenAnswer((_) async => [
    HealthDataPoint(
      value: NumericHealthValue(numericValue: 75.0),
      type: HealthDataType.HEART_RATE,
      unit: HealthDataUnit.BEATS_PER_MINUTE,
      dateFrom: DateTime.now().subtract(Duration(seconds: 1)),
      dateTo: DateTime.now(),
      sourcePlatform: HealthPlatformType.appleHealth,
      sourceDeviceId: 'test-device',
      sourceId: 'test-source',
      sourceName: 'Test',
    ),
  ]);
  
  // Act
  await service.startPolling();
  
  // Assert
  expect(service.isPolling, isTrue);
  expect(service.hrvStream, emits(isA<HrvReading>()));
});
```

### Fix 2: Device Connection Button Test

**File:** `test/features/biometric/presentation/widgets/device_connection_button_test.dart`

**Investigation Steps:**

1. Read the actual widget implementation
2. Identify which color property is used (backgroundColor vs side.color)
3. Update test assertion to match implementation

**Possible Fix Options:**

**Option A: Widget uses backgroundColor**
```dart
test('status chip shows correct color for each state', () async {
  // ... setup ...
  final connectedChip = tester.widget<Chip>(find.byType(Chip));
  expect(connectedChip.backgroundColor, Colors.green); // ✅ Use backgroundColor
});
```

**Option B: Widget uses side.color but different shade**
```dart
test('status chip shows correct color for each state', () async {
  // ... setup ...
  final connectedChip = tester.widget<Chip>(find.byType(Chip));
  expect(connectedChip.side?.color, Colors.green[700]); // ✅ Use correct shade
});
```

**Option C: Test provider not setting correct state**
```dart
biometricConnectionStatusProvider.overrideWith(
  () => TestBiometricConnectionStatus(ConnectionStatus.connected), // ✅ Ensure connected
),
```

---

## Implementation Priority

### High Priority (Blocking)
1. ✅ Fix health service mock injection (affects 9 tests)
2. ✅ Add permission setup to polling tests

### Medium Priority (Non-blocking)
3. ⚠️ Fix device button color test (affects 1 test)
   - Requires widget implementation review
   - May be intentional design choice

### Low Priority (Optional)
4. Add more comprehensive health data mocking
5. Add edge case tests for permission flows

---

## Expected Results After Fixes

### Before Fixes
- Total: 204 tests
- Passed: 194 (95%)
- Failed: 10 (5%)

### After Fixes
- Total: 204 tests
- Passed: 203-204 (99-100%)
- Failed: 0-1 (0-0.5%)

The device button color test may remain failing if it's a design choice rather than a bug.

---

## Next Steps

1. Apply Fix 1 (health service mock injection)
2. Run tests to verify 9 failures resolved
3. Investigate Fix 2 (device button color)
4. Apply Fix 2 if needed
5. Run final test suite
6. Update coverage data