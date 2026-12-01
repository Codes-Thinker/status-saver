import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;
  final MediaQueryData _mq;

  Responsive(this.context) : _mq = MediaQuery.of(context);

  double get width => _mq.size.width;
  double get height => _mq.size.height;

  // Device breakpoints
  bool get isSmallPhone => width < 360;
  bool get isTablet => width >= 600;

  // Horizontal page padding
  double get horizontalPadding =>
      isTablet ? 24.0 : (isSmallPhone ? 12.0 : 16.0);

  // Grid columns (2 on phones, 3 on tablets)
  int get featureGridColumns => isTablet ? 3 : 2;

  // Banner height adapted to screen height & device type
  double get bannerHeight {
    if (isTablet) return 175.0;
    if (height < 680) return 128.0;
    return 146.0;
  }

  // Aspect ratio for dashboard cards so text never overflows on small screens
  double get dashboardCardAspectRatio {
    if (isTablet) return 1.25;
    if (isSmallPhone) return 0.98;
    return 1.12;
  }

  // Scaled font size with safe clamping (prevents huge/tiny text)
  double sp(double size) {
    final scale = (width / 390.0).clamp(0.85, 1.2);
    return size * scale;
  }

  // Scaled spacing/size
  double dp(double size) {
    final scale = (width / 390.0).clamp(0.88, 1.25);
    return size * scale;
  }
}
