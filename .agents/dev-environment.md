# DEVELOPMENT ENVIRONMENT CONFIGURATION

All development tools and SDKs are installed on the B: drive, which is designated as the development drive.

## Installation Paths

- **Flutter SDK**: `B:\flutter\`
- **Flutter executable**: `B:\flutter\bin\flutter.bat`
- **Dart SDK**: `B:\flutter\bin\cache\dart-sdk\`
- **Dart executable**: `B:\flutter\bin\cache\dart-sdk\bin\dart.exe`

## Command Reference

### Flutter Commands
```powershell
# Clean build artifacts
B:\flutter\bin\flutter.bat clean

# Install dependencies
B:\flutter\bin\flutter.bat pub get

# Run the app (desktop)
B:\flutter\bin\flutter.bat run -d windows

# Run tests
B:\flutter\bin\flutter.bat test

# Check Flutter installation
B:\flutter\bin\flutter.bat doctor
```

### Dart Commands
```powershell
# Run build_runner for code generation
B:\flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner build --delete-conflicting-outputs

# Watch mode for continuous code generation
B:\flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner watch --delete-conflicting-outputs

# Run Dart scripts
B:\flutter\bin\cache\dart-sdk\bin\dart.exe run <script_name>
```

## Important Notes

- **Always use full paths** to executables when running commands to ensure IDEs and build tools reference the correct B: drive installations rather than defaulting to system-wide installations on other drives.
- The B: drive is the **development drive** - all project-related tools should be installed here.
- If commands fail with "command not found", verify the full path is being used.
- VS Code's integrated terminal may have Flutter/Dart in PATH, but external terminals may not.

## IDE Configuration

### VS Code Settings
Ensure VS Code is configured to use the B: drive Flutter SDK:
```json
{
  "dart.flutterSdkPath": "B:\\flutter",
  "dart.sdkPath": "B:\\flutter\\bin\\cache\\dart-sdk"
}
```

## Troubleshooting

**Problem**: Commands not found in terminal
**Solution**: Use full paths as shown above

**Problem**: Wrong Flutter/Dart version being used
**Solution**: Verify paths point to B: drive installations

**Problem**: Build runner fails
**Solution**: Run `flutter clean` and `flutter pub get` first, then retry build_runner