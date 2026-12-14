import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';

class AutoSaveSettingsService {
  static const String _settingsKey = 'auto_save_settings_v1';
  static const String _savedIdentifiersKey = 'auto_saved_status_ids_v1';
  static const String _legacyEnabledKey = 'settings_auto_save_to_gallery_v1';

  final Future<SharedPreferences> Function() _loadPreferences;
  final FlutterSecureStorage? _legacySecureStorage;

  AutoSaveSettingsService({
    SharedPreferences? preferences,
    FlutterSecureStorage? legacySecureStorage,
  }) : _loadPreferences = preferences == null
           ? SharedPreferences.getInstance
           : (() => Future.value(preferences)),
       _legacySecureStorage =
           legacySecureStorage ??
           (preferences == null ? const FlutterSecureStorage() : null);

  Future<AutoSaveSettings> loadSettings() async {
    final preferences = await _loadPreferences();
    final rawSettings = preferences.getString(_settingsKey);
    if (rawSettings != null) return AutoSaveSettings.decode(rawSettings);

    final legacyValue = await _legacySecureStorage?.read(
      key: _legacyEnabledKey,
    );
    if (legacyValue == null) return const AutoSaveSettings();
    if (legacyValue != 'true' && legacyValue != 'false') {
      throw const FormatException('Stored auto-save setting is invalid.');
    }

    final settings = AutoSaveSettings(autoSaveEnabled: legacyValue == 'true');
    await saveSettings(settings);
    return settings;
  }

  Future<void> saveSettings(AutoSaveSettings settings) async {
    final preferences = await _loadPreferences();
    final saved = await preferences.setString(_settingsKey, settings.encode());
    if (!saved) throw StateError('Could not save auto-save settings.');
  }

  Future<Set<String>> loadAutoSavedIdentifiers() async {
    final preferences = await _loadPreferences();
    return (preferences.getStringList(_savedIdentifiersKey) ?? []).toSet();
  }

  Future<void> addAutoSavedIdentifier(String identifier) async {
    await addAutoSavedIdentifiers([identifier]);
  }

  Future<void> addAutoSavedIdentifiers(Iterable<String> newIdentifiers) async {
    final preferences = await _loadPreferences();
    final identifiers = await loadAutoSavedIdentifiers();
    identifiers.addAll(newIdentifiers);
    final saved = await preferences.setStringList(
      _savedIdentifiersKey,
      identifiers.toList(),
    );
    if (!saved) throw StateError('Could not record an auto-saved status.');
  }
}
