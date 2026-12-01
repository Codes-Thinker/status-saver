import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import '../utils/responsive.dart';

class MediaTypeSwitcher extends StatelessWidget {
  final int selectedIndex; // 0 = Photos, 1 = Videos
  final ValueChanged<int> onChanged;

  const MediaTypeSwitcher({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Container(
      height: r.dp(46),
      padding: EdgeInsets.all(r.dp(4)),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(r.dp(14)),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [_buildTab(r, 'Photos', 0), _buildTab(r, 'Videos', 1)],
      ),
    );
  }

  Widget _buildTab(Responsive r, String label, int index) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(r.dp(10)),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.textDark : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: r.sp(13.5),
            ),
          ),
        ),
      ),
    );
  }
}
