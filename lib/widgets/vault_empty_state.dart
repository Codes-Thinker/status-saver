import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class VaultEmptyState extends StatelessWidget {
  final VoidCallback? onAddMediaTap;

  const VaultEmptyState({
    super.key,
    this.onAddMediaTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: r.dp(64),
              height: r.dp(64),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(r.dp(20)),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                color: AppColors.primary,
                size: r.dp(30),
              ),
            ),
            SizedBox(height: r.dp(14)),
            Text(
              'No Private Media Yet',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: r.sp(17),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: r.dp(6)),
            Text(
              'Private photos and videos stay only on this device. Uninstalling the app or clearing app data may delete local vault items and PIN data.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(12.5),
              ),
            ),
            if (onAddMediaTap != null) ...[
              SizedBox(height: r.dp(16)),
              OutlinedButton.icon(
                onPressed: onAddMediaTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(r.dp(12)),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Private Media'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}