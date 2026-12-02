import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class PlanOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final String period;
  final String? badgeText;
  final bool isSelected;
  final VoidCallback onTap;

  const PlanOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.period,
    required this.isSelected,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.dp(16), vertical: r.dp(14)),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.06)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(r.dp(16)),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: r.dp(22),
            ),
            SizedBox(width: r.dp(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: r.sp(15.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (badgeText != null) ...[
                        SizedBox(width: r.dp(8)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: r.dp(7),
                            vertical: r.dp(2),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(r.dp(6)),
                          ),
                          child: Text(
                            badgeText!,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: r.sp(10),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: r.dp(2)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: r.sp(12),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: r.dp(8)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(15),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  period,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(11.5),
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
