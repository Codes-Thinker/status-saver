import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/content/support_content.dart';
import 'package:watsapp_status_sever/screens/help_support_screen.dart';
import 'package:watsapp_status_sever/services/support_email_service.dart';

void main() {
  testWidgets('shows thank-you after returning from the email app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HelpSupportScreen(emailService: _SuccessfulSupportEmailService()),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.text(SupportContent.emailReturnThankYou), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text(SupportContent.emailReturnThankYou), findsOneWidget);

    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text(SupportContent.emailReturnThankYou), findsNothing);
  });

  testWidgets('shows FAQs and support email fallback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HelpSupportScreen(emailService: _FailingSupportEmailService()),
      ),
    );

    expect(find.text(SupportContent.screenTitle), findsOneWidget);
    expect(find.text(SupportContent.faqs.first.question), findsOneWidget);
    expect(find.text(SupportContent.contactButtonLabel), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '${SupportContent.emailLaunchFailure} ${SupportContent.emailAddress}.',
      ),
      findsOneWidget,
    );
  });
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

class _SuccessfulSupportEmailService extends SupportEmailService {
  @override
  Future<SupportEmailResult> openSupportEmail() async {
    return const SupportEmailResult(launched: true, message: '');
  }
}
