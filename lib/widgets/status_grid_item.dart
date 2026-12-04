import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_thumb.dart';

class StatusGridItem extends StatelessWidget {
  final StatusItem item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onSelectToggle;

  const StatusGridItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTap,
    required this.onLongPress,
    required this.onSelectToggle,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final badgeSize = r.dp(24);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(r.dp(12)),
            child: Container(
              color: AppColors.surfaceCard,
              child: StatusThumb(item: item),
            ),
          ),
          if (isSelected)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r.dp(12)),
                border: Border.all(color: AppColors.primary, width: 2.5),
                color: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
          if (item.type == MediaType.video)
            Center(
              child: Container(
                padding: EdgeInsets.all(r.dp(8)),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: r.dp(22),
                ),
              ),
            ),
          if (item.type == MediaType.video)
            Positioned(
              left: r.dp(7),
              bottom: r.dp(7),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.dp(7),
                  vertical: r.dp(4),
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(r.dp(7)),
                ),
                child: Text(
                  'VIDEO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.sp(9),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          Positioned(
            top: r.dp(6),
            right: r.dp(6),
            child: GestureDetector(
              onTap: onSelectToggle,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.primary : Colors.black45,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.white70,
                    width: 1.8,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: r.dp(15),
                        color: AppColors.textDark,
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
