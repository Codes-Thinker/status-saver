import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';

enum StatusCategory {
  all('All'),
  love('Love'),
  birthday('Birthday'),
  motivational('Motivational');

  final String label;
  const StatusCategory(this.label);
}

class StatusTemplate {
  final String id;
  final StatusCategory category;
  final String text;
  final List<Color> colors;

  const StatusTemplate({
    required this.id,
    required this.category,
    required this.text,
    required this.colors,
  });
}

const List<StatusTemplate> statusTemplates = [
  StatusTemplate(
    id: '1',
    category: StatusCategory.motivational,
    text: 'Keep Going\nEvery Day',
    colors: [AppColors.primary, AppColors.secondary],
  ),
  StatusTemplate(
    id: '2',
    category: StatusCategory.motivational,
    text: 'Small Steps\nBig Results',
    colors: [AppColors.waBusinessTeal, AppColors.makerPurple],
  ),
  StatusTemplate(
    id: '3',
    category: StatusCategory.love,
    text: 'Always By\nYour Side',
    colors: [AppColors.favPink, AppColors.vaultAmber],
  ),
  StatusTemplate(
    id: '4',
    category: StatusCategory.love,
    text: 'Pure Heart\nTrue Bond',
    colors: [AppColors.makerPurple, AppColors.favPink],
  ),
  StatusTemplate(
    id: '5',
    category: StatusCategory.birthday,
    text: 'Happy Birthday\nMake a Wish',
    colors: [AppColors.savedBlue, AppColors.waBusinessTeal],
  ),
  StatusTemplate(
    id: '6',
    category: StatusCategory.birthday,
    text: 'Another Year\nMore Blessings',
    colors: [AppColors.vaultAmber, AppColors.primaryDark],
  ),
];
