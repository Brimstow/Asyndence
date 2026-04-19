# Phase 2B Research Summary

## Research Completed: 2026-04-30

Comprehensive research conducted using Exa, Brave, and Ref MCP tools to inform Phase 2B architectural decisions.

---

## 1. Dependency Management Best Practices

### Key Findings:
- **`flutter pub get`**: Fetches dependencies, respects `pubspec.lock` for consistency
- **`flutter pub upgrade`**: Updates to latest versions within constraints
- **Lock file**: Critical for team consistency and reproducible builds
- **Timing**: Run immediately after adding dependencies to `pubspec.yaml`

### Decision:
✅ Run `flutter pub get` after dependency changes
✅ Use version constraints (^) for flexibility
✅ Commit `pubspec.lock` to version control

**Source**: Flutter official docs, pub.dev best practices

---

## 2. Health Package Selection

### Comparison: health vs health_connector

| Feature | health (v11.0+) | health_connector |
|---------|----------------|------------------|
| Maintenance | ✅ Official CARP | ✅ Production-grade |
| API Complexity | ✅ Simple | ❌ Complex |
| Data Types | ~50 types | 150+ types |
| Platform Support | HealthKit + Health Connect | HealthKit + Health Connect |
| Type Safety | Runtime | ✅ Compile-time |
| Incremental Sync | ❌ No | ✅ Yes |
| Flutter Version | ≥3.0 | ≥3.35.7 |
| Use Case | General health apps | Enterprise health platforms |

### Decision:
✅ **Use `health` package** for PULSE

**Rationale**:
1. PULSE focuses on HRV/heart rate (not 150+ data types)
2. Simpler API aligns with "build end-to-end working products" philosophy
3. Better backward compatibility (Flutter 3.0+)
4. Sufficient for biometric timer use case
5. Easier to maintain and debug

**Sources**: 
- pub.dev/packages/health
- pub.dev/packages/health_connector
- CARP Health Package 11.0 release notes

---

## 3. Background Data Collection Strategy

### Research Findings:

**Foreground Service** (Recommended):
- ✅ Reliable BLE connections
- ✅ User-visible notification (transparency)
- ✅ Not killed by battery optimization
- ✅ Continuous data collection during timer sessions
- ❌ Requires persistent notification

**Background Tasks**:
- ❌ Unreliable (killed by OS)
- ❌ Limited execution time (~10 seconds)
- ❌ Complex battery optimization handling
- ❌ Poor for continuous BLE connections

### Platform-Specific Implementation:

**iOS**:
```xml
<!-- Info.plist -->
<key>UIBackgroundModes</key>
<array>
    <string>bluetooth-central</string>
</array>
```
- Use `FlutterBluePlus.setOptions(restoreState: true)` for app wake-up
- System wakes app for BLE events
- ~10 second execution window

**Android**:
- Use `flutter_background_service` package
- Foreground service with notification
- Full control over execution time
- Better battery management

### Decision:
✅ **Foreground Service during active timer sessions**

**Strategy**:
1. Start foreground service when timer starts
2. Maintain BLE connection during session
3. Stop service when timer pauses/stops
4. No background collection when inactive
5. Aligns with privacy-first design (user knows when data is collected)

**Sources**:
- Medium: "Handling Background Services in Flutter" (Android 14 & iOS 17)
- Vibe Studio: "Background Tasks & Services Best Practices"
- flutter_background_service documentation

---

## 4. UI Implementation Strategy

### Research Findings:

**Successful Flutter Development Patterns**:
1. Build complete vertical slices (backend → UI)
2. Test real user flows immediately
3. Iterate based on actual usage
4. Avoid over-engineering before validation

### Decision:
✅ **End-to-end minimal viable UI in Phase 2B**

**Phase 2B Scope** (Minimal UI):
- Device connection button
- Connection status indicator
- Live HRV display widget
- Data source selector (BLE/Health/Mock)

**Phase 2C Scope** (Full Dashboard):
- Historical data charts
- Session analytics
- Detailed HRV metrics
- Advanced visualizations

**Rationale**:
- Allows testing BLE/Health integration with real UI feedback
- Validates architecture before building complex UI
- Aligns with "build end-to-end working products" philosophy
- Faster iteration cycles

**Sources**: Flutter community best practices, agile development principles

---

## 5. Permission Handling Strategy

### Research Findings:

**Android Permission Best Practices**:
- Request just-in-time (when feature is used)
- Show educational UI before requesting
- Handle all states: granted, denied, permanently denied
- Use `permission_handler` package for cross-platform consistency

**iOS Permission Best Practices**:
- HealthKit doesn't allow permission enumeration (privacy)
- Always request, system handles if already granted
- Bluetooth permissions shown on first use
- Educational UI improves grant rates

### Decision:
✅ **Just-in-time permission requests, phased approach**

**Permission Flow**:
1. **BLE Permissions**: When user taps "Connect Device"
   - Show educational dialog explaining why
   - Request BLUETOOTH_SCAN + BLUETOOTH_CONNECT
   - Handle denial gracefully

2. **Health Permissions**: When user enables health sync
   - Explain health data usage
   - Request READ_HEART_RATE permission
   - iOS: Request blindly (system handles)

3. **Location** (Android only, if needed):
   - Only if using BLE for location features
   - Not required for basic heart rate monitoring

**Implementation**:
```dart
// Educational dialog → Permission request → Handle result
await showEducationalDialog();
final status = await Permission.bluetooth.request();
if (status.isGranted) {
  // Proceed with BLE
} else if (status.isPermanentlyDenied) {
  // Guide to settings
}
```

**Sources**:
- Android Developer Docs: "Request Runtime Permissions"
- health package GitHub issues (#146)
- permission_handler documentation

---

## 6. TDD Approach for Phase 2B

### Research Findings:

**Test-Driven Development Best Practices**:
1. Write tests for domain logic first (pure functions)
2. Unit tests for datasources (mock external dependencies)
3. Integration tests for repositories (test data flow)
4. Widget tests for UI components
5. End-to-end tests for complete flows

### Decision:
✅ **TDD with pragmatic test coverage**

**Testing Strategy**:

**Priority 1: Domain Logic** (Already Complete)
- ✅ HRV metrics calculations
- ✅ Intensity classification
- ✅ Value objects

**Priority 2: Datasources** (Phase 2B)
- BLE device scanner (mock FlutterBluePlus)
- BLE heart rate service (mock device)
- Health platform service (mock health package)

**Priority 3: Repository Integration**
- Data source priority logic
- Stream merging
- Error handling

**Priority 4: UI Components**
- Connection button states
- Status indicator updates
- HRV display formatting

**Priority 5: End-to-End** (Phase 2C)
- Complete user flows
- Real device testing

**Test Coverage Goals**:
- Domain logic: 100%
- Datasources: 80%+
- Repository: 80%+
- UI widgets: 60%+

**Sources**: Flutter testing best practices, TDD principles

---

## 7. Flutter Blue Plus Connection Management

### Research Findings:

**Connection State Management**:
```dart
// Listen for disconnection
device.connectionState.listen((state) {
  if (state == BluetoothConnectionState.disconnected) {
    // Reconnect logic or notify user
    print("${device.disconnectReason?.code}");
  }
});

// Auto-connect mode
await device.connect(autoConnect: true);
```

**Error Handling**:
- All errors thrown as exceptions (no stream errors)
- Platform-specific error codes
- Automatic cleanup on disconnect

**Best Practices**:
1. Use `device.cancelWhenDisconnected(subscription)` for cleanup
2. Always re-discover services after reconnection
3. Handle connection timeouts gracefully
4. Use autoConnect for devices that may be temporarily unavailable

**Sources**:
- flutter_blue_plus GitHub README
- flutter_blue_plus API documentation

---

## Implementation Recommendations

### Immediate Actions:
1. ✅ Dependencies resolved (freezed upgraded to 2.5.8)
2. ✅ All Phase 2B packages downloaded

### Implementation Order:
1. **Health Platform Service** (2 hours)
   - Wrapper for health package
   - Permission handling
   - Read heart rate data

2. **Update BiometricRepositoryImpl** (2 hours)
   - Integrate BLE + Health + Mock
   - Stream merging with RxDart
   - Priority logic

3. **Riverpod Providers** (1.5 hours)
   - StreamProvider for live data
   - StateProvider for connection
   - StateProvider for data source

4. **Platform Permissions** (1.5 hours)
   - Info.plist (iOS)
   - AndroidManifest.xml (Android)
   - Runtime permission service

5. **Minimal UI Components** (2 hours)
   - Connection button
   - Status indicator
   - Live HRV display
   - Data source selector

6. **Testing** (2 hours)
   - Unit tests for Health service
   - Integration tests for repository
   - Widget tests for UI

**Total Estimated Time**: 11 hours

---

## Key Architectural Decisions

1. ✅ Use `health` package (not health_connector)
2. ✅ Foreground service for background collection
3. ✅ Minimal viable UI in Phase 2B
4. ✅ Just-in-time permission requests
5. ✅ TDD approach with pragmatic coverage
6. ✅ Stream-based architecture with RxDart

---

## References

- Flutter Official Documentation
- pub.dev package documentation
- Medium: Flutter background services
- Vibe Studio: Background tasks best practices
- Android Developer Docs: Runtime permissions
- flutter_blue_plus GitHub repository
- CARP Health Package release notes