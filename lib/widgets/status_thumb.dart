import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';

class StatusThumb extends StatelessWidget {
  static final Map<String, Future<Uint8List?>> _videoThumbnailCache = {};

  final StatusItem item;

  const StatusThumb({super.key, required this.item});

  bool get _isRemote =>
      item.path.startsWith('http://') || item.path.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (item.type == MediaType.video) {
      return FutureBuilder<Uint8List?>(
        future: _getVideoThumbnail(item.path),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done ||
              snapshot.hasError ||
              bytes == null) {
            return _placeholder(isVideo: true);
          }

          return Image.memory(bytes, fit: BoxFit.cover, errorBuilder: _error);
        },
      );
    }

    if (_isRemote) {
      return Image.network(item.path, fit: BoxFit.cover, errorBuilder: _error);
    }

    return Image.file(File(item.path), fit: BoxFit.cover, errorBuilder: _error);
  }

  Future<Uint8List?> _getVideoThumbnail(String videoPath) {
    return _videoThumbnailCache.putIfAbsent(
      videoPath,
      () => _createVideoThumbnail(videoPath),
    );
  }

  Future<Uint8List?> _createVideoThumbnail(String videoPath) async {
    try {
      if (!_isRemote && !await File(videoPath).exists()) return null;

      return await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 256,
        quality: 70,
      );
    } catch (error, stackTrace) {
      debugPrint('Could not create video thumbnail: $error\n$stackTrace');
      return null;
    }
  }

  Widget _error(BuildContext context, Object error, StackTrace? stack) {
    return _placeholder(isVideo: item.type == MediaType.video);
  }

  Widget _placeholder({required bool isVideo}) {
    return ColoredBox(
      color: AppColors.surfaceLight,
      child: Icon(
        isVideo ? Icons.videocam_outlined : Icons.image_outlined,
        color: AppColors.textSecondary,
      ),
    );
  }
}
