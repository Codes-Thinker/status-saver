import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/subcription_widgets.dart';

class AdFreeScreen extends StatefulWidget {
  const AdFreeScreen({super.key});

  @override
  State<AdFreeScreen> createState() => _AdFreeScreenState();
}

class _AdFreeScreenState extends State<AdFreeScreen> {
  int _selectedPlan = 0; // 0 = Yearly, 1 = Monthly

  void _onUpgradeTap() {
    final planName = _selectedPlan == 0 ? 'Yearly' : 'Monthly';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$planName ad-free plan selected'),
        behavior: SnackBarBehavior.floating,
        duration: kSnackBarDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
          child: Column(
            children: [
              SizedBox(height: r.dp(8)),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    width: r.dp(36),
                    height: r.dp(36),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      Icons.close,
                      color: AppColors.textPrimary,
                      size: r.dp(18),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: r.dp(76),
                height: r.dp(76),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.primary,
                  size: r.dp(38),
                ),
              ),
              SizedBox(height: r.dp(20)),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(25),
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                  children: [
                    const TextSpan(text: 'Enjoy an\n'),
                    TextSpan(
                      text: 'Ad-Free',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    const TextSpan(text: ' Experience'),
                  ],
                ),
              ),
              SizedBox(height: r.dp(10)),
              Text(
                'Save statuses and create text statuses cleanly without ad interruptions.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: r.sp(13),
                  height: 1.4,
                ),
              ),
              SizedBox(height: r.dp(28)),
              PlanOptionTile(
                title: 'Yearly',
                subtitle: 'Save more with annual access',
                price: 'Rs 4,000',
                period: '/ year',
                badgeText: 'POPULAR',
                isSelected: _selectedPlan == 0,
                onTap: () => setState(() => _selectedPlan = 0),
              ),
              SizedBox(height: r.dp(12)),
              PlanOptionTile(
                title: 'Monthly',
                subtitle: 'Flexible billing, cancel anytime',
                price: 'Rs 350',
                period: '/ month',
                isSelected: _selectedPlan == 1,
                onTap: () => setState(() => _selectedPlan = 1),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: r.dp(48),
                child: ElevatedButton(
                  onPressed: _onUpgradeTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(r.dp(14)),
                    ),
                  ),
                  child: Text(
                    'Go Ad-Free',
                    style: TextStyle(
                      fontSize: r.sp(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: r.dp(8)),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Continue with Ads',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'Auto-renews. Cancel anytime in Google Play.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: r.sp(11),
                ),
              ),
              SizedBox(height: r.dp(12)),
            ],
          ),
        ),
      ),
    );
  }
}
