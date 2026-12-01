import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class VaultHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isUnlocked;

  const VaultHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.isUnlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Column(
      children: [
        Container(
          width: r.dp(74),
          height: r.dp(74),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: r.dp(22),
                spreadRadius: r.dp(2),
              ),
            ],
          ),
          child: Icon(
            isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
            color: Colors.white,
            size: r.dp(32),
          ),
        ),
        SizedBox(height: r.dp(18)),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(22),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: r.dp(6)),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: r.sp(13),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
