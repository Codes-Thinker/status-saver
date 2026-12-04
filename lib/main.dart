import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/statusmaker_provider.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_controller.dart';
import 'package:watsapp_status_sever/screens/splash_screen.dart';
import 'package:watsapp_status_sever/utils/app_theme.dart';
import 'providers/navigation_provider.dart';
import 'providers/status_provider.dart';
import 'providers/vault_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StatusSaverApp());
}

class StatusSaverApp extends StatelessWidget {
  const StatusSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) {
            final controller = AutoSaveSettingsController();
            unawaited(controller.loadSettings());
            return controller;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = StatusProvider();
            unawaited(provider.initialize());
            unawaited(provider.autoSaveStatusesOnAppOpen());
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => VaultProvider()),
        ChangeNotifierProvider(create: (_) => StatusMakerProvider()),
      ],
      child: MaterialApp(
        title: 'Status Saver',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          final clampedScale = mediaQuery.textScaler.clamp(
            minScaleFactor: 0.85,
            maxScaleFactor: 1.2,
          );
          return MediaQuery(
            data: mediaQuery.copyWith(textScaler: clampedScale),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
