import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/screens/setting_screen.dart';
import 'package:watsapp_status_sever/screens/status_browser_screen.dart';
import 'package:watsapp_status_sever/screens/status_text_maker.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/home_feature_card.dart';
import 'package:watsapp_status_sever/widgets/home_promo_card.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_screen.dart';
import '../models/status_item.dart';
import '../providers/navigation_provider.dart';
import '../providers/status_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _showPlaceholderSnack(String label) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(
          '$label coming up next!',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = context.read<NavigationProvider>();
    final statusProvider = context.watch<StatusProvider>();
    final r = Responsive(context);

    final savedCount =
        statusProvider.getSavedByType(MediaType.photo).length +
        statusProvider.getSavedByType(MediaType.video).length;
    final favCount = statusProvider.favoriteStatuses.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          r.horizontalPadding,
          r.dp(12),
          r.horizontalPadding,
          r.dp(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Saver',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(22),
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                  icon: Icon(
                    Icons.settings_outlined,
                    color: AppColors.textPrimary,
                    size: r.dp(24),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.dp(12)),

            // Top Auto-Animating Cards
            HomeTopCard(
              onVaultTap: () => _showPlaceholderSnack('Private Vault'),
            ),
            SizedBox(height: r.dp(16)),

            // 6 Distinct Feature Cards Grid
            GridView.count(
              crossAxisCount: r.featureGridColumns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: r.dp(12),
              crossAxisSpacing: r.dp(12),
              childAspectRatio: r.dashboardCardAspectRatio,
              children: [
                DashboardFeatureCard(
                  variant: 0,
                  title: 'WhatsApp Status',
                  subtitle: 'View & Save',
                  badgeText: 'WA',
                  icon: Icons.chat_rounded,
                  accentColor: AppColors.waGreen,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StatusBrowserScreen(
                        source: StatusSource.whatsapp,
                      ),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  variant: 1,
                  title: 'WhatsApp Business',
                  subtitle: 'Business Media',
                  badgeText: 'BIZ',
                  icon: Icons.business_center_rounded,
                  accentColor: AppColors.waBusinessTeal,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StatusBrowserScreen(
                        source: StatusSource.whatsappBusiness,
                      ),
                    ),
                  ),
                ),
                // DashboardFeatureCard(
                //   variant: 2,
                //   title: 'Saved Media',
                //   subtitle: 'Your Downloads',
                //   badgeText: savedCount > 0 ? '$savedCount' : null,
                //   icon: Icons.download_rounded,
                //   accentColor: AppColors.savedBlue,
                //   onTap: () => navProvider.setIndex(1),
                // ),
                // DashboardFeatureCard(
                //   variant: 3,
                //   title: 'Favorites',
                //   subtitle: 'Starred Items',
                //   badgeText: favCount > 0 ? '$favCount' : null,
                //   icon: Icons.favorite_rounded,
                //   accentColor: AppColors.favPink,
                //   onTap: () => navProvider.setIndex(2),
                // ),
                DashboardFeatureCard(
                  variant: 4,
                  title: 'Private Vault',
                  subtitle: 'PIN Protected',
                  badgeText: 'LOCK',
                  icon: Icons.lock_rounded,
                  accentColor: AppColors.vaultAmber,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyVaultScreen(),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  variant: 5,
                  title: 'Text Status Maker',
                  subtitle: 'Create & Share',
                  icon: Icons.text_fields_rounded,
                  accentColor: AppColors.makerPurple,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TextStatusMakerScreen(),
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
