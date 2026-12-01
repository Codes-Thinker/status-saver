import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusPreviewCard extends StatelessWidget {
  final String text;
  final Color textColor;
  final List<Color> colors;
  final double scale;
  final String? fontFamily;
  final FontWeight fontWeight;
  final FontStyle fontStyle;
  final double letterSpacing;
  final VoidCallback onTap;

  const StatusPreviewCard({
    super.key,
    required this.text,
    required this.textColor,
    required this.colors,
    required this.scale,
    this.fontFamily,
    required this.fontWeight,
    required this.fontStyle,
    required this.letterSpacing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final isEmpty = text.trim().isEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: r.dp(20), vertical: r.dp(18)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.dp(18)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Text(
          isEmpty ? 'Tap to type' : text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isEmpty ? textColor.withValues(alpha: 0.75) : textColor,
            fontSize: r.sp(22) * scale,
            fontFamily: fontFamily,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            letterSpacing: letterSpacing,
            height: 1.3,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.22),
                offset: const Offset(0, 1.5),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
