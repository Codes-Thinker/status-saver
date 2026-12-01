import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import '../utils/responsive.dart';

class PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  const PrimaryActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return SizedBox(
      width: double.infinity,
      height: r.dp(50),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.dp(14)),
          ),
        ),
        icon: icon != null
            ? Icon(icon, size: r.dp(20))
            : const SizedBox.shrink(),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: r.sp(15), fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
