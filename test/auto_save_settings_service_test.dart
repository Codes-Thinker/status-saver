import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('persists enabled state, one destination, and media type', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AutoSaveSettingsService(preferences: preferences);

    await service.saveSettings(
      const AutoSaveSettings(
        autoSaveEnabled: true,
        saveDestination: AutoSaveDestination.privateFolder,
        autoSaveMediaType: AutoSaveMediaType.videos,
      ),
    );

    final loaded = await AutoSaveSettingsService(
      preferences: preferences,
    ).loadSettings();

    expect(loaded.autoSaveEnabled, isTrue);
    expect(loaded.saveDestination, AutoSaveDestination.privateFolder);
    expect(loaded.autoSaveMediaType, AutoSaveMediaType.videos);
    expect(loaded.includes(MediaType.video), isTrue);
    expect(loaded.includes(MediaType.photo), isFalse);
  });

  test('defaults to disabled, Gallery, and both media types', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final settings = await AutoSaveSettingsService(
      preferences: preferences,
    ).loadSettings();

    expect(settings.autoSaveEnabled, isFalse);
    expect(settings.saveDestination, AutoSaveDestination.gallery);
    expect(settings.autoSaveMediaType, AutoSaveMediaType.both);
  });
}
