import 'package:flutter/material.dart';
import '../providers/navigation_provider.dart';

class AutoBannerItem {
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final void Function(BuildContext context, NavigationProvider navProvider)
  onTap;

  const AutoBannerItem({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });
}
