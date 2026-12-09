import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/screens/ad_payment_screen.dart';
import 'package:watsapp_status_sever/screens/status_browser_screen.dart';
import 'package:watsapp_status_sever/screens/status_text_maker.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/home_feature_card.dart';
import 'package:watsapp_status_sever/widgets/home_promo_card.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_screen.dart';
import '../models/status_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Widget _whatsAppBusinessIcon(Responsive responsive) {
    return SizedBox.square(
      dimension: responsive.dp(26),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            CupertinoIcons.chat_bubble_fill,
            color: Colors.white,
            size: responsive.dp(26),
          ),
          Text(
            'B',
            style: TextStyle(
              color: AppColors.waBusinessTeal,
              fontSize: responsive.sp(11),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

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
                  tooltip: 'Ad Free',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdFreeScreen()),
                  ),
                  icon: Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.primary,
                    size: r.dp(24),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.dp(12)),

            // Top Auto-Animating Cards
            const HomeTopCard(),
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
                  icon: CupertinoIcons.chat_bubble_2_fill,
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
                  icon: CupertinoIcons.chat_bubble_fill,
                  iconWidget: _whatsAppBusinessIcon(r),
                  accentColor: AppColors.waBusinessTeal,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StatusBrowserScreen(
                        source: StatusSource.whatsappBusiness,
                      ),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  variant: 4,
                  title: 'Private Vault',
                  subtitle: 'PIN Protected',
                  badgeText: 'LOCK',
                  icon: CupertinoIcons.lock_fill,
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
                  icon: CupertinoIcons.textformat,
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
