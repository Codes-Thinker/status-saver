import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import '../utils/responsive.dart';

class PromoBannerCard extends StatelessWidget {
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final String? backgroundImageAsset;
  final VoidCallback? onTap;

  const PromoBannerCard({
    super.key,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    this.backgroundImageAsset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final promoImage = backgroundImageAsset;
    final accentColor = gradientColors.isNotEmpty
        ? gradientColors.first
        : AppColors.primary;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(r.dp(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.dp(18)),
        child: Container(
          height: r.dp(120),
          padding: EdgeInsets.symmetric(horizontal: r.dp(16)),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(r.dp(18)),
            border: Border.all(color: AppColors.border, width: 1),
            image: promoImage == null
                ? null
                : DecorationImage(
                    image: AssetImage(promoImage),
                    fit: BoxFit.cover,
                  ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.dp(8),
                        vertical: r.dp(2.5),
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(r.dp(7)),
                      ),
                      child: Text(
                        tag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: r.sp(9.5),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    SizedBox(height: r.dp(6)),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: r.dp(3)),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: r.sp(11.5),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (promoImage == null) ...[
                SizedBox(width: r.dp(12)),
                Container(
                  width: r.dp(52),
                  height: r.dp(52),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(r.dp(14)),
                  ),
                  child: Icon(icon, color: accentColor, size: r.dp(25)),
                ),
              ] else
                SizedBox(width: r.dp(64)),
            ],
          ),
        ),
      ),
    );
  }
}
