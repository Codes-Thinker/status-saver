import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusViewerActionBar extends StatelessWidget {
  final bool isSaved;
  final bool isFavorite;
  final bool isSaving;
  final bool isSharing;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onFavorite;

  const StatusViewerActionBar({
    super.key,
    required this.isSaved,
    required this.isFavorite,
    required this.isSaving,
    required this.isSharing,
    required this.onSave,
    required this.onShare,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        r.horizontalPadding,
        r.dp(8),
        r.horizontalPadding,
        r.dp(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: isSaved
                  ? Icons.check_circle_rounded
                  : Icons.download_rounded,
              label: isSaved ? 'Saved' : 'Save',
              isActive: isSaved,
              isLoading: isSaving,
              onPressed: isSaved || isSaving ? null : onSave,
            ),
          ),
          Expanded(
            child: _ActionButton(
              icon: Icons.share_rounded,
              label: 'Share',
              isLoading: isSharing,
              onPressed: isSharing ? null : onShare,
            ),
          ),
          Expanded(
            child: _ActionButton(
              icon: isFavorite ? Icons.favorite : Icons.favorite_border,
              label: 'Favorite',
              isActive: isFavorite,
              activeColor: AppColors.favPink,
              onPressed: onFavorite,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isLoading;
  final Color activeColor;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isActive = false,
    this.isLoading = false,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final color = isActive ? activeColor : AppColors.textSecondary;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: EdgeInsets.symmetric(vertical: r.dp(4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox(
              width: r.dp(22),
              height: r.dp(22),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          else
            Icon(icon, size: r.dp(22)),
          SizedBox(height: r.dp(3)),
          Text(label, style: TextStyle(fontSize: r.sp(11))),
        ],
      ),
    );
  }
}
