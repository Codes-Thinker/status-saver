import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusViewerHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final StatusItem item;
  final int current;
  final int total;
  final String? titleOverride;
  final VoidCallback onBack;

  const StatusViewerHeader({
    super.key,
    required this.item,
    required this.current,
    required this.total,
    this.titleOverride,
    required this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final title =
        titleOverride ??
        (item.source == StatusSource.whatsappBusiness
            ? 'WhatsApp Business'
            : 'WhatsApp Status');

    return AppBar(
      backgroundColor: AppColors.scaffoldBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: onBack,
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: r.sp(16),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            item.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: r.sp(12),
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
      actions: [
        Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.dp(16)),
            child: Text(
              '$current / $total',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(13),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
