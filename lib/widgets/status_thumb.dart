import 'dart:io';

import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';

class StatusThumb extends StatelessWidget {
  final StatusItem item;

  const StatusThumb({super.key, required this.item});

  bool get _isRemote =>
      item.path.startsWith('http://') || item.path.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (!_isRemote && item.type == MediaType.video) {
      return const ColoredBox(
        color: AppColors.surfaceLight,
        child: Icon(Icons.videocam_outlined, color: AppColors.textSecondary),
      );
    }

    if (_isRemote) {
      return Image.network(
        item.path,
        fit: BoxFit.cover,
        errorBuilder: _error,
      );
    }

    return Image.file(
      File(item.path),
      fit: BoxFit.cover,
      errorBuilder: _error,
    );
  }

  Widget _error(BuildContext context, Object error, StackTrace? stack) {
    return const ColoredBox(
      color: AppColors.surfaceLight,
      child: Icon(Icons.image_outlined, color: AppColors.textSecondary),
    );
  }
}
