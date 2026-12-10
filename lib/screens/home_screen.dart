import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/navigation_provider.dart';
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
                    CupertinoIcons.star_circle_fill,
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

            // Home feature cards
            GridView.count(
              crossAxisCount: r.featureGridColumns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: r.dp(12),
              crossAxisSpacing: r.dp(12),
              childAspectRatio: r.dashboardCardAspectRatio,
              children: [
                DashboardFeatureCard(
                  title: 'WhatsApp Status',
                  subtitle: 'View & Save',
                  imagePath: 'assets/featurecrad/image.png_1b535fd0.jpg',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StatusBrowserScreen(
                        source: StatusSource.whatsapp,
                      ),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  title: 'WhatsApp Business',
                  subtitle: 'Business Media',
                  imagePath: 'assets/featurecrad/image.png_b701b42a.jpg',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StatusBrowserScreen(
                        source: StatusSource.whatsappBusiness,
                      ),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  title: 'Private Vault',
                  subtitle: 'PIN Protected',
                  imagePath: 'assets/featurecrad/pvv.webp',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyVaultScreen(),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  title: 'Text Status Maker',
                  subtitle: 'Create & Share',
                  imagePath: 'assets/featurecrad/stt.webp',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TextStatusMakerScreen(),
                    ),
                  ),
                ),
                DashboardFeatureCard(
                  title: 'Favorites',
                  subtitle: 'Your favorite statuses',
                  imagePath: 'assets/featurecrad/image.png_4fb00592.jpg',
                  onTap: () => context.read<NavigationProvider>().setIndex(2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
