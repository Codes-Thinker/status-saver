import 'package:shared_preferences/shared_preferences.dart';

class StatusPermissionPromptService {
  static const String _promptShownKey = 'status_permission_prompt_shown_v1';

  final Future<SharedPreferences> Function() _loadPreferences;

  StatusPermissionPromptService({SharedPreferences? preferences})
    : _loadPreferences = preferences == null
          ? SharedPreferences.getInstance
          : (() => Future.value(preferences));

  Future<bool> claimFirstLaunchPrompt() async {
    final preferences = await _loadPreferences();
    if (preferences.getBool(_promptShownKey) == true) return false;

    final saved = await preferences.setBool(_promptShownKey, true);
    if (!saved) {
      throw StateError('Could not save status permission prompt state.');
    }
    return true;
  }
}
