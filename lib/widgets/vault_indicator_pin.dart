import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class VaultPinIndicator extends StatelessWidget {
  final int length;
  final int filledCount;
  final bool hasError;

  const VaultPinIndicator({
    super.key,
    this.length = 4,
    required this.filledCount,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final activeColor = hasError ? const Color(0xFFDC2626) : AppColors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (index) {
        final isFilled = index < filledCount;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: EdgeInsets.symmetric(horizontal: r.dp(9)),
          width: r.dp(15),
          height: r.dp(15),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? activeColor : Colors.transparent,
            border: Border.all(
              color: isFilled ? activeColor : AppColors.textSecondary,
              width: 1.6,
            ),
          ),
        );
      }),
    );
  }
}
