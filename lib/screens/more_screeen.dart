import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/content/privacy_policy_content.dart';
import 'package:watsapp_status_sever/content/support_content.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/ad_payment_screen.dart';
import 'package:watsapp_status_sever/screens/auto_save_screen.dart';
import 'package:watsapp_status_sever/screens/help_support_screen.dart';
import 'package:watsapp_status_sever/screens/privacy_policy_screen.dart';
import 'package:watsapp_status_sever/screens/storage_cleanup.dart';
import 'package:watsapp_status_sever/screens/status_text_maker.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_screen.dart';
import 'package:watsapp_status_sever/widgets/setting_banner_card.dart';
import 'package:watsapp_status_sever/widgets/setting_option_tile.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final AppStorageService _storageService = AppStorageService();
  String _storageSummary = 'Calculating storage...';

  @override
  void initState() {
    super.initState();
    _refreshStorageSummary();
  }

  Future<void> _refreshStorageSummary() async {
    try {
      final usage = await _storageService.getStorageUsage();
      if (!mounted) return;

      setState(() {
        _storageSummary =
            '${AppStorageService.formatBytes(usage.totalBytes)} used • '
            '${AppStorageService.formatBytes(usage.savedMediaBytes)} saved • '
            '${AppStorageService.formatBytes(usage.cacheBytes)} cache';
      });
    } catch (error, stackTrace) {
      debugPrint('Could not calculate app storage: $error\n$stackTrace');
      if (!mounted) return;

      setState(() => _storageSummary = 'Storage usage unavailable');
      _showInfoSnack(context, 'Could not calculate app storage.');
    }
  }

  Future<void> _openStorageCleanup() async {
    final statusProvider = context.read<StatusProvider>();

    await showStorageCleanupSheet(
      context,
      storageService: _storageService,
      onSavedMediaCleared: statusProvider.clearSavedStatuses,
    );

    if (!mounted) return;
    await _refreshStorageSummary();
  }

  void _showInfoSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), duration: kSnackBarDuration));
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          r.horizontalPadding,
          r.dp(14),
          r.horizontalPadding,
          r.dp(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: r.sp(26),
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            SizedBox(height: r.dp(16)),

            PromoBannerCard(
              tag: 'PRO UNLOCK',
              title: 'Remove Ads',
              subtitle: 'Enjoy Status Saver without any ads',
              icon: CupertinoIcons.star_circle_fill,
              backgroundImageAsset: 'assets/featurecrad/proo.jpeg',
              gradientColors: const [
                Color(0xFF0D9488),
                Color(0xFF0284C7),
                Color(0xFF0F172A),
              ],
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AdFreeScreen())),
            ),

            SizedBox(height: r.dp(16)),

            Column(
              children: [
                SettingsOptionTile(
                  icon: CupertinoIcons.arrow_down_circle_fill,
                  iconColor: AppColors.primary,
                  title: 'Auto Save',
                  subtitle: 'Save new statuses automatically',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AutoSaveScreen()),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(20)),
                  child: Divider(
                    color: AppColors.border.withValues(alpha: 0.6),
                    height: 1,
                  ),
                ),

                SettingsOptionTile(
                  icon: CupertinoIcons.archivebox,
                  iconColor: AppColors.savedBlue,
                  title: 'Storage',
                  subtitle: _storageSummary,
                  onTap: _openStorageCleanup,
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(20)),
                  child: Divider(
                    color: AppColors.border.withValues(alpha: 0.6),
                    height: 1,
                  ),
                ),

                SettingsOptionTile(
                  icon: CupertinoIcons.lock_fill,
                  iconColor: AppColors.vaultAmber,
                  title: 'Private Vault',
                  subtitle: 'Hide & protect with PIN',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyVaultScreen(),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(20)),
                  child: Divider(
                    color: AppColors.border.withValues(alpha: 0.6),
                    height: 1,
                  ),
                ),

                SettingsOptionTile(
                  icon: CupertinoIcons.textformat,
                  iconColor: AppColors.makerPurple,
                  title: 'Text Status Maker',
                  subtitle: 'Create your own status',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TextStatusMakerScreen(),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(20)),
                  child: Divider(
                    color: AppColors.border.withValues(alpha: 0.6),
                    height: 1,
                  ),
                ),

                SettingsOptionTile(
                  icon: CupertinoIcons.headphones,
                  iconColor: AppColors.savedBlue,
                  title: SupportContent.screenTitle,
                  subtitle: SupportContent.contactSubtitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(20)),
                  child: Divider(
                    color: AppColors.border.withValues(alpha: 0.6),
                    height: 1,
                  ),
                ),

                SettingsOptionTile(
                  icon: CupertinoIcons.shield_lefthalf_fill,
                  iconColor: AppColors.primary,
                  title: PrivacyPolicyContent.screenTitle,
                  subtitle: PrivacyPolicyContent.screenSubtitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
