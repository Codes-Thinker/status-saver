import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_video_controls.dart';

class StatusMediaPreview extends StatefulWidget {
  final StatusItem item;

  const StatusMediaPreview({super.key, required this.item});

  @override
  State<StatusMediaPreview> createState() => _StatusMediaPreviewState();
}

class _StatusMediaPreviewState extends State<StatusMediaPreview> {
  VideoPlayerController? _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.item.type == MediaType.video) {
      _initializeVideo();
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) {
      unawaited(_disposeControllerSafely(controller));
    }
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    if (kIsWeb) {
      _setError('Video preview is not supported on this platform.');
      return;
    }
    if (widget.item.path.isEmpty) {
      _setError('This video is unavailable.');
      return;
    }

    VideoPlayerController? controller;
    try {
      final file = File(widget.item.path);
      if (!await file.exists()) {
        _setError('This video is no longer available.');
        return;
      }
      if (!mounted) return;

      controller = VideoPlayerController.file(file);
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        await _disposeControllerSafely(controller);
        return;
      }
      setState(() => _controller = controller);
    } catch (error, stackTrace) {
      debugPrint('Could not initialize status video: $error\n$stackTrace');
      if (controller != null) {
        await _disposeControllerSafely(controller);
      }
      _setError('This video could not be played.');
    }
  }

  Future<void> _disposeControllerSafely(
    VideoPlayerController controller,
  ) async {
    try {
      await controller.dispose();
    } catch (error, stackTrace) {
      debugPrint('Could not dispose status video: $error\n$stackTrace');
    }
  }

  void _setError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return _UnavailableMedia(message: _errorMessage!);
    }

    if (widget.item.type == MediaType.photo) {
      if (widget.item.path.isEmpty) {
        return const _UnavailableMedia(message: 'This photo is unavailable.');
      }
      return Image.file(
        File(widget.item.path),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            const _UnavailableMedia(message: 'This photo is unavailable.'),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final aspectRatio = controller.value.aspectRatio;
    final safeAspectRatio = aspectRatio.isFinite && aspectRatio > 0
        ? aspectRatio
        : 16 / 9;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: safeAspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
        ),
        StatusVideoControls(controller: controller),
      ],
    );
  }
}

class _UnavailableMedia extends StatelessWidget {
  final String message;

  const _UnavailableMedia({required this.message});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(r.dp(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              color: Colors.white70,
              size: r.dp(42),
            ),
            SizedBox(height: r.dp(12)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: r.sp(14)),
            ),
          ],
        ),
      ),
    );
  }
}
