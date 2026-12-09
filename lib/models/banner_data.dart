import 'package:flutter/material.dart';
import '../providers/navigation_provider.dart';

class AutoBannerItem {
  final String tag;
  final String title;
  final String subtitle;
  final String imagePath;
  final void Function(BuildContext context, NavigationProvider navProvider)
  onTap;

  const AutoBannerItem({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.onTap,
  });
}
