import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import '../utils/responsive.dart';

class DashboardFeatureCard extends StatelessWidget {
  final int variant; // Kept for API compatibility
  final String title;
  final String subtitle;
  final String? badgeText;
  final IconData icon;
  final Widget? iconWidget;
  final Color accentColor;
  final VoidCallback onTap;

  const DashboardFeatureCard({
    super.key,
    required this.variant,
    required this.title,
    required this.subtitle,
    this.badgeText,
    required this.icon,
    this.iconWidget,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(r.dp(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.dp(18)),
        child: Container(
          padding: EdgeInsets.all(r.dp(14)),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(r.dp(18)),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Centered Icon with its own accentColor
              Container(
                width: r.dp(44),
                height: r.dp(44),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(r.dp(14)),
                ),
                child:
                    iconWidget ??
                    Icon(icon, color: Colors.white, size: r.dp(22)),
              ),

              // Bottom Centered Text Block
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: r.sp(13.5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: r.dp(2)),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: r.sp(11),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
