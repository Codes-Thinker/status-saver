import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_template.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusCategoryBar extends StatelessWidget {
  final StatusCategory selected;
  final ValueChanged<StatusCategory> onSelect;

  const StatusCategoryBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return SizedBox(
      height: r.dp(36),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
        itemCount: StatusCategory.values.length,
        separatorBuilder: (_, __) => SizedBox(width: r.dp(8)),
        itemBuilder: (context, i) {
          final item = StatusCategory.values[i];
          final active = item == selected;

          return GestureDetector(
            onTap: () => onSelect(item),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: r.dp(15)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(r.dp(20)),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                item.label,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textPrimary,
                  fontSize: r.sp(12.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
