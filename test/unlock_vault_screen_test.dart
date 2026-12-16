import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/screens/unlock_vault_screen.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/widgets/vault_header.dart';

void main() {
  testWidgets(
    'wrong PIN replaces the helper subtitle with a red attempt message',
    (tester) async {
      final service = _FakeVaultService(
        const PinVerifyResult(
          isUnlocked: false,
          remainingAttempts: 4,
          errorMessage: 'Incorrect PIN. 4 attempts left.',
        ),
      );
      await _pumpUnlockScreen(tester, service);
      expect(find.text('Forgot PIN?'), findsNothing);

      final helper = tester.widget<Text>(
        find.text('Enter your 4-digit PIN to unlock'),
      );
      expect(helper.style?.color, AppColors.textSecondary);

      await _enterPin(tester);
      await tester.pumpAndSettle();

      final message = find.text('Incorrect PIN. 4 attempts left.');
      expect(message, findsOneWidget);
      expect(
        tester.widget<Text>(message).style?.color,
        const Color(0xFFDC2626),
      );
      expect(
        find.descendant(of: find.byType(VaultHeader), matching: message),
        findsOneWidget,
      );
    },
  );

  testWidgets('lockout countdown is red in the subtitle line', (tester) async {
    final service = _FakeVaultService(
      const PinVerifyResult(
        isUnlocked: false,
        remainingAttempts: 0,
        lockoutRemaining: Duration(seconds: 30),
        errorMessage: 'Too many failed attempts.',
      ),
    );
    await _pumpUnlockScreen(tester, service);

    await _enterPin(tester);
    await tester.pump();

    final message = find.text('Too many attempts. Wait 30s.');
    expect(message, findsOneWidget);
    expect(tester.widget<Text>(message).style?.color, const Color(0xFFDC2626));
    expect(
      find.descendant(of: find.byType(VaultHeader), matching: message),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _pumpUnlockScreen(
  WidgetTester tester,
  VaultService service,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(home: UnlockVaultScreen(vaultService: service)),
  );
}

Future<void> _enterPin(WidgetTester tester) async {
  for (final digit in ['1', '2', '3', '4']) {
    await tester.tap(find.text(digit));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _FakeVaultService extends VaultService {
  final PinVerifyResult result;

  _FakeVaultService(this.result);

  @override
  Future<PinVerifyResult> verifyPin(String pin) async => result;
}
