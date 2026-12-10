import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watsapp_status_sever/services/status_permission_prompt_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('claims the first-launch permission prompt only once', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = StatusPermissionPromptService(preferences: preferences);

    expect(await service.claimFirstLaunchPrompt(), isTrue);
    expect(await service.claimFirstLaunchPrompt(), isFalse);
    expect(
      await StatusPermissionPromptService(
        preferences: preferences,
      ).claimFirstLaunchPrompt(),
      isFalse,
    );
  });
}
