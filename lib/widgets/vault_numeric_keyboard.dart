import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class VaultNumericKeypad extends StatelessWidget {
  final bool enabled;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;

  const VaultNumericKeypad({
    super.key,
    this.enabled = true,
    required this.onDigitPressed,
    required this.onBackspacePressed,
  });

  static const List<List<String>> _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'del'],
  ];

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _rows.map((row) {
        return Padding(
          padding: EdgeInsets.only(bottom: r.dp(14)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) {
                return SizedBox(width: r.dp(68), height: r.dp(68));
              }
              if (key == 'del') {
                return SizedBox(
                  width: r.dp(68),
                  height: r.dp(68),
                  child: IconButton(
                    onPressed: enabled ? onBackspacePressed : null,
                    icon: Icon(
                      Icons.backspace_outlined,
                      color: enabled
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      size: r.dp(22),
                    ),
                  ),
                );
              }
              return _CircleDigitKey(
                digit: key,
                enabled: enabled,
                onTap: () => onDigitPressed(key),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _CircleDigitKey extends StatelessWidget {
  final String digit;
  final bool enabled;
  final VoidCallback onTap;

  const _CircleDigitKey({
    required this.digit,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final size = r.dp(68);

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: enabled ? AppColors.surfaceLight : AppColors.surfaceCard,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          splashColor: AppColors.primary.withValues(alpha: 0.16),
          child: Center(
            child: Text(
              digit,
              style: TextStyle(
                color: enabled
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: r.sp(22),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
