import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StorageCircularGauge extends StatelessWidget {
  final String usedText;
  final String quotaText;
  final String badgeText;
  final double progress;

  const StorageCircularGauge({
    super.key,
    required this.usedText,
    required this.quotaText,
    required this.badgeText,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final size = r.dp(176);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: r.dp(11),
              backgroundColor: AppColors.surfaceLight.withValues(alpha: 0.5),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF10B981),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                usedText,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: r.sp(22),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                quotaText,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: r.sp(11.5),
                ),
              ),
              SizedBox(height: r.dp(6)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.dp(9),
                  vertical: r.dp(3),
                ),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(r.dp(16)),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(10),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StorageItemActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final bool enabled;
  final VoidCallback onTap;

  const StorageItemActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    const green = Color(0xFF10B981);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.dp(14), vertical: r.dp(12)),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(r.dp(16)),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: r.dp(40),
            height: r.dp(40),
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(r.dp(12)),
            ),
            child: Icon(icon, color: green, size: r.dp(20)),
          ),
          SizedBox(width: r.dp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(11.5),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: r.dp(8)),
          InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(r.dp(18)),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.dp(12),
                vertical: r.dp(7),
              ),
              decoration: BoxDecoration(
                color: enabled
                    ? green.withValues(alpha: 0.2)
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(r.dp(18)),
              ),
              child: Text(
                buttonText,
                style: TextStyle(
                  color: enabled
                      ? const Color(0xFF34D399)
                      : AppColors.textSecondary,
                  fontSize: r.sp(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StorageActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool enabled;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  const StorageActionButton({
    super.key,
    required this.label,
    this.icon,
    this.enabled = true,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return SizedBox(
      width: double.infinity,
      height: r.dp(46),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: backgroundColor,
          disabledBackgroundColor: AppColors.surfaceLight,
          foregroundColor: foregroundColor,
          disabledForegroundColor: AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.dp(14)),
            side: borderColor != null
                ? BorderSide(color: borderColor!, width: 1)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: r.dp(18)),
              SizedBox(width: r.dp(8)),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: r.sp(13.5),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
