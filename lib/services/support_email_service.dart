import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watsapp_status_sever/content/support_content.dart';

class SupportEmailResult {
  final bool launched;
  final String message;

  const SupportEmailResult({required this.launched, required this.message});
}

class SupportEmailService {
  const SupportEmailService();

  Future<SupportEmailResult> openSupportEmail() async {
    try {
      final emailUri = Uri(
        scheme: 'mailto',
        path: SupportContent.emailAddress,
        queryParameters: {
          'subject': SupportContent.emailSubject,
          'body': SupportContent.emailBody,
        },
      );
      final launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return const SupportEmailResult(launched: true, message: '');
      }
    } catch (error, stackTrace) {
      debugPrint('Could not open support email: $error\n$stackTrace');
    }

    return SupportEmailResult(
      launched: false,
      message:
          '${SupportContent.emailLaunchFailure} '
          '${SupportContent.emailAddress}.',
    );
  }
}
