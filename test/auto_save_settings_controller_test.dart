import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_controller.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';
import 'package:watsapp_status_sever/screens/auto_save_screen.dart';
import 'package:watsapp_status_sever/widgets/auto_save_scree.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and caches saved options, then persists changes', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AutoSaveSettingsService(preferences: preferences);
    await service.saveSettings(
      const AutoSaveSettings(
        autoSaveEnabled: true,
        saveDestination: AutoSaveDestination.privateFolder,
        autoSaveMediaType: AutoSaveMediaType.photos,
      ),
    );
    final controller = AutoSaveSettingsController(settingsService: service);
    addTearDown(controller.dispose);

    expect(controller.isLoading, isFalse);
    expect(controller.settings, isNull);

    await controller.loadSettings();

    expect(controller.isLoading, isFalse);
    expect(controller.settings?.autoSaveEnabled, isTrue);
    expect(
      controller.settings?.saveDestination,
      AutoSaveDestination.privateFolder,
    );
    expect(controller.settings?.autoSaveMediaType, AutoSaveMediaType.photos);

    final saved = await controller.updateSettings(
      controller.settings!.copyWith(
        autoSaveMediaType: AutoSaveMediaType.videos,
      ),
    );

    expect(saved, isTrue);
    expect(controller.settings?.autoSaveMediaType, AutoSaveMediaType.videos);
    expect(
      (await service.loadSettings()).autoSaveMediaType,
      AutoSaveMediaType.videos,
    );
  });

  testWidgets('keeps controls hidden until saved settings finish loading', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = _DelayedSettingsService(preferences);
    final controller = AutoSaveSettingsController(settingsService: service);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: AutoSaveScreen()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Gallery'), findsNothing);

    final loading = controller.loadSettings();
    await tester.pump();
    expect(find.byType(Switch), findsNothing);
    service.completer.complete(
      const AutoSaveSettings(
        autoSaveEnabled: true,
        saveDestination: AutoSaveDestination.privateFolder,
        autoSaveMediaType: AutoSaveMediaType.videos,
      ),
    );
    await loading;
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    final privateFolder = find.ancestor(
      of: find.text('Private Folder'),
      matching: find.byType(AutoSaveDestChip),
    );
    expect(tester.widget<AutoSaveDestChip>(privateFolder).selected, isTrue);
    final videos = find.ancestor(
      of: find.text('Videos'),
      matching: find.byType(AutoSaveDestChip),
    );
    expect(tester.widget<AutoSaveDestChip>(videos).selected, isTrue);
  });
}

class _DelayedSettingsService extends AutoSaveSettingsService {
  final Completer<AutoSaveSettings> completer = Completer<AutoSaveSettings>();

  _DelayedSettingsService(SharedPreferences preferences)
    : super(preferences: preferences);

  @override
  Future<AutoSaveSettings> loadSettings() => completer.future;
}
