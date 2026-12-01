import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class StatusExportResult {
  final bool ok;
  final String message;

  const StatusExportResult({required this.ok, required this.message});
}

class StatusExportService {
  static const String albumName = 'Status Saver';

  Future<StatusExportResult> savePreview(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    try {
      final file = await _captureToTempFile(boundaryKey, pixelRatio: pixelRatio);
      if (file == null) {
        return const StatusExportResult(
          ok: false,
          message: 'Could not capture the status. Try again.',
        );
      }

      final allowed = await Gal.hasPermission(toAlbum: true);
      if (!allowed) {
        final granted = await Gal.requestPermission(toAlbum: true);
        if (!granted) {
          return const StatusExportResult(
            ok: false,
            message: 'Gallery permission is needed to save.',
          );
        }
      }

      try {
        await Gal.putImage(file.path, album: albumName);
      } on GalException catch (e) {
        if (e.type != GalExceptionType.permissionDenied) rethrow;
        await Gal.putImage(file.path);
      }

      return const StatusExportResult(ok: true, message: 'Saved to gallery');
    } on GalException catch (e) {
      return StatusExportResult(ok: false, message: _galMessage(e));
    } catch (_) {
      return const StatusExportResult(
        ok: false,
        message: 'Could not save the status.',
      );
    }
  }

  Future<StatusExportResult> sharePreview(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
    Rect? shareOrigin,
    bool postToWhatsApp = false,
  }) async {
    try {
      final file = await _captureToTempFile(boundaryKey, pixelRatio: pixelRatio);
      if (file == null) {
        return const StatusExportResult(
          ok: false,
          message: 'Could not capture the status. Try again.',
        );
      }

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(file.path, mimeType: 'image/png', name: 'status.png'),
          ],
          title: postToWhatsApp ? 'Post to WhatsApp Status' : 'Share status',
          sharePositionOrigin: shareOrigin,
        ),
      );

      if (result.status == ShareResultStatus.dismissed) {
        return const StatusExportResult(ok: false, message: 'Share cancelled');
      }

      if (postToWhatsApp) {
        return const StatusExportResult(
          ok: true,
          message: 'Choose WhatsApp, then tap Status',
        );
      }
      return const StatusExportResult(ok: true, message: 'Ready to share');
    } catch (_) {
      return StatusExportResult(
        ok: false,
        message: postToWhatsApp
            ? 'Could not open sharing for WhatsApp.'
            : 'Could not share the status.',
      );
    }
  }

  Future<File?> _captureToTempFile(
    GlobalKey boundaryKey, {
    required double pixelRatio,
  }) async {
    final bytes = await _capturePng(boundaryKey, pixelRatio: pixelRatio);
    if (bytes == null || bytes.isEmpty) return null;

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/status_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<List<int>?> _capturePng(
    GlobalKey boundaryKey, {
    required double pixelRatio,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) return null;

    await WidgetsBinding.instance.endOfFrame;
    final object = context.findRenderObject();
    if (object is! RenderRepaintBoundary) return null;

    if (object.debugNeedsPaint) {
      await WidgetsBinding.instance.endOfFrame;
    }

    final ratio = pixelRatio.clamp(1.0, 3.0);
    final image = await object.toImage(pixelRatio: ratio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  String _galMessage(GalException error) {
    switch (error.type) {
      case GalExceptionType.permissionDenied:
        return 'Gallery permission was denied.';
      case GalExceptionType.notEnoughSpace:
        return 'Not enough space to save this status.';
      case GalExceptionType.notSupportedFormat:
        return 'This image format cannot be saved.';
      case GalExceptionType.unexpected:
        return 'Could not save the status.';
    }
  }
}
