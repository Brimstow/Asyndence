import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:pulse/core/platform/linux_platform_service.dart';
import 'package:pulse/core/platform/macos_platform_service.dart';
import 'package:pulse/core/platform/noop_platform_service.dart';
import 'package:pulse/core/platform/platform_initializer.dart';
import 'package:pulse/core/platform/platform_providers.dart';
import 'package:pulse/core/platform/platform_service.dart';
import 'package:pulse/core/platform/windows_platform_service.dart';
import 'package:pulse/core/theme/app_theme.dart';
import 'package:pulse/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final PlatformService service;
  if (Platform.isWindows) {
    service = WindowsPlatformService();
  } else if (Platform.isMacOS) {
    service = MacosPlatformService();
  } else if (Platform.isLinux) {
    service = LinuxPlatformService();
  } else {
    service = NoopPlatformService();
  }

  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    await windowManager.ensureInitialized();
  }
  await service.initialize();

  runApp(
    ProviderScope(
      overrides: [platformServiceProvider.overrideWithValue(service)],
      child: const PulseApp(),
    ),
  );
}

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) => PlatformInitializer(
    child: MaterialApp.router(
      title: 'PULSE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: appRouter,
    ),
  );
}
