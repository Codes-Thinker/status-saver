import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/content/support_content.dart';
import 'package:watsapp_status_sever/services/support_email_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class HelpSupportScreen extends StatefulWidget {
  final SupportEmailService emailService;

  const HelpSupportScreen({
    super.key,
    this.emailService = const SupportEmailService(),
  });

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with WidgetsBindingObserver {
  bool _awaitingEmailReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_awaitingEmailReturn) return;

    _awaitingEmailReturn = false;
    if (!mounted) return;
    _showSnack(SupportContent.emailReturnThankYou);
  }

  Future<void> _contactSupport() async {
    final result = await widget.emailService.openSupportEmail();
    if (!mounted) return;

    if (result.launched) {
      _awaitingEmailReturn = true;
      return;
    }

    _showSnack(result.message);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(title: const Text(SupportContent.screenTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          r.horizontalPadding,
          r.dp(16),
          r.horizontalPadding,
          r.dp(24),
        ),
        children: [
          Text(
            SupportContent.introTitle,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: r.sp(22),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: r.dp(6)),
          Text(
            SupportContent.introSubtitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: r.sp(14),
            ),
          ),
          SizedBox(height: r.dp(22)),
          Text(
            SupportContent.faqSectionTitle,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: r.sp(17),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: r.dp(8)),
          Material(
            color: AppColors.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(r.dp(16)),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var index = 0; index < SupportContent.faqs.length; index++)
                  ExpansionTile(
                    key: PageStorageKey<String>(
                      SupportContent.faqs[index].question,
                    ),
                    title: Text(
                      SupportContent.faqs[index].question,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: r.sp(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    childrenPadding: EdgeInsets.fromLTRB(
                      r.dp(16),
                      0,
                      r.dp(16),
                      r.dp(14),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          SupportContent.faqs[index].answer,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: r.sp(13),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SizedBox(height: r.dp(22)),
          Container(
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
                  SupportContent.contactSectionTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(17),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.dp(4)),
                Text(
                  SupportContent.contactSubtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(13),
                  ),
                ),
                SizedBox(height: r.dp(14)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _contactSupport,
                    icon: const Icon(Icons.email_outlined),
                    label: const Text(SupportContent.contactButtonLabel),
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
