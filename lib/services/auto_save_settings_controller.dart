import 'package:flutter/foundation.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';

class AutoSaveSettingsController extends ChangeNotifier {
  final AutoSaveSettingsService _settingsService;

  AutoSaveSettings? _settings;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  AutoSaveSettingsController({AutoSaveSettingsService? settingsService})
    : _settingsService = settingsService ?? AutoSaveSettingsService();

  AutoSaveSettings? get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadSettings() async {
    if (_settings != null || _isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _settingsService.loadSettings();
    } catch (error, stackTrace) {
      debugPrint('Could not load Auto Save settings: $error\n$stackTrace');
      _errorMessage = 'Could not load Auto Save settings.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSettings(AutoSaveSettings settings) async {
    final previousSettings = _settings;
    if (previousSettings == null || _isLoading || _isSaving) return false;

    _settings = settings;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _settingsService.saveSettings(settings);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Could not save Auto Save settings: $error\n$stackTrace');
      _settings = previousSettings;
      _errorMessage = 'Could not save this Auto Save setting.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
