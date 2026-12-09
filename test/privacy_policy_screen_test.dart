import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/content/privacy_policy_content.dart';
import 'package:watsapp_status_sever/content/support_content.dart';
import 'package:watsapp_status_sever/screens/privacy_policy_screen.dart';
import 'package:watsapp_status_sever/services/support_email_service.dart';

void main() {
  testWidgets('shows privacy sections and support email', (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));

    expect(find.text(PrivacyPolicyContent.screenTitle), findsOneWidget);
    expect(find.text(PrivacyPolicyContent.summaryTitle), findsOneWidget);
    expect(
      find.textContaining(PrivacyPolicyContent.effectiveDate),
      findsOneWidget,
    );
    expect(
      find.text(PrivacyPolicyContent.sections.first.title),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text(SupportContent.emailAddress),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(SupportContent.emailAddress), findsOneWidget);
  });

  testWidgets('shows fallback if support email cannot be opened', (
    tester,
  ) async {
    _setTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: PrivacyPolicyScreen(emailService: _FailingSupportEmailService()),
      ),
    );

    await tester.scrollUntilVisible(
      find.byType(ElevatedButton),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '${SupportContent.emailLaunchFailure} '
        '${SupportContent.emailAddress}.',
      ),
      findsOneWidget,
    );
  });
}

void _setTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FailingSupportEmailService extends SupportEmailService {
  @override
  Future<SupportEmailResult> openSupportEmail() async {
    return SupportEmailResult(
      launched: false,
      message:
          '${SupportContent.emailLaunchFailure} '
          '${SupportContent.emailAddress}.',
    );
  }
}
