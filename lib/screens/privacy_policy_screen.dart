import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/content/privacy_policy_content.dart';
import 'package:watsapp_status_sever/content/support_content.dart';
import 'package:watsapp_status_sever/services/support_email_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final SupportEmailService emailService;

  const PrivacyPolicyScreen({
    super.key,
    this.emailService = const SupportEmailService(),
  });

  Future<void> _contactSupport(BuildContext context) async {
    final result = await emailService.openSupportEmail();
    if (!context.mounted || result.launched) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result.message)));
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(title: const Text(PrivacyPolicyContent.screenTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          r.horizontalPadding,
          r.dp(16),
          r.horizontalPadding,
          r.dp(24),
        ),
        children: [
          Container(
            padding: EdgeInsets.all(r.dp(18)),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.waGreen],
              ),
              borderRadius: BorderRadius.circular(r.dp(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: r.dp(30),
                ),
                SizedBox(height: r.dp(12)),
                Text(
                  PrivacyPolicyContent.summaryTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.sp(19),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: r.dp(8)),
                Text(
                  PrivacyPolicyContent.summary,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: r.sp(13),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: r.dp(14)),
                Text(
                  '${PrivacyPolicyContent.effectiveDateLabel}: '
                  '${PrivacyPolicyContent.effectiveDate}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.sp(12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: r.dp(16)),
          for (final section in PrivacyPolicyContent.sections) ...[
            Container(
              margin: EdgeInsets.only(bottom: r.dp(10)),
              padding: EdgeInsets.all(r.dp(16)),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(r.dp(16)),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: r.sp(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: r.dp(8)),
                  Text(
                    section.body,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: r.sp(13),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Container(
            margin: EdgeInsets.only(top: r.dp(6)),
            padding: EdgeInsets.all(r.dp(16)),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(r.dp(16)),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PrivacyPolicyContent.contactTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(17),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.dp(5)),
                Text(
                  PrivacyPolicyContent.contactSubtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(13),
                  ),
                ),
                SizedBox(height: r.dp(3)),
                SelectableText(
                  SupportContent.emailAddress,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: r.sp(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: r.dp(12)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _contactSupport(context),
                    icon: const Icon(Icons.email_outlined),
                    label: const Text(PrivacyPolicyContent.contactButtonLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
