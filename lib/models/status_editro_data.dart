import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/widgets/status_editor_panel.dart';

const List<StatusFontOption> kStatusFonts = [
  StatusFontOption(
    name: 'Modern',
    sample: 'Style',
    weight: FontWeight.w600,
    letterSpacing: 0.4,
  ),
  StatusFontOption(
    name: 'Bold',
    sample: 'Bold',
    weight: FontWeight.w800,
    letterSpacing: 0.3,
  ),
  StatusFontOption(
    name: 'Headline',
    sample: 'POSTER',
    weight: FontWeight.w900,
    letterSpacing: 1.4,
  ),
  StatusFontOption(
    name: 'Script',
    sample: 'Grace',
    weight: FontWeight.w600,
    style: FontStyle.italic,
    letterSpacing: 0.8,
  ),
  StatusFontOption(
    name: 'Elegant',
    sample: 'Royal',
    weight: FontWeight.w700,
    fontFamily: 'serif',
    letterSpacing: 0.6,
  ),
  StatusFontOption(
    name: 'Elegant Italic',
    sample: 'Charm',
    weight: FontWeight.w600,
    fontFamily: 'serif',
    style: FontStyle.italic,
    letterSpacing: 0.7,
  ),
  StatusFontOption(
    name: 'Wide',
    sample: 'VIBE',
    weight: FontWeight.w700,
    letterSpacing: 2.8,
  ),
  StatusFontOption(
    name: 'Light',
    sample: 'Soft',
    weight: FontWeight.w300,
    letterSpacing: 0.8,
  ),
  StatusFontOption(
    name: 'Typewriter',
    sample: 'Notes',
    weight: FontWeight.w700,
    fontFamily: 'monospace',
    letterSpacing: 0.5,
  ),
  StatusFontOption(
    name: 'Heavy',
    sample: 'STRONG',
    weight: FontWeight.w900,
    letterSpacing: 0.5,
  ),
];

const List<Color> kStatusTextColors = [
  Colors.white,
  Color(0xFFFFF8E7),
  AppColors.vaultAmber,
  Color(0xFFFACC15),
  Color(0xFF34D399),
  AppColors.waGreen,
  AppColors.waBusinessTeal,
  Color(0xFF38BDF8),
  AppColors.savedBlue,
  AppColors.secondary,
  AppColors.makerPurple,
  AppColors.favPink,
  Color(0xFFFF8A65),
  AppColors.textPrimary,
];

const List<List<Color>> kStatusBackgrounds = [
  [AppColors.primary, AppColors.secondary],
  [AppColors.waBusinessTeal, AppColors.makerPurple],
  [AppColors.favPink, AppColors.vaultAmber],
  [AppColors.savedBlue, AppColors.waBusinessTeal],
  [AppColors.makerPurple, AppColors.favPink],
  [AppColors.vaultAmber, AppColors.primaryDark],
  [Color(0xFF2B5876), Color(0xFF4E4376)],
  [Color(0xFF134E5E), Color(0xFF71B280)],
  [Color(0xFFB83B5E), Color(0xFFF08A5D)],
  [Color(0xFF8E54E9), Color(0xFF4776E6)],
];
