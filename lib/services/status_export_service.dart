import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/whatsapp_target_service.dart';

class StatusExportResult {
  final bool ok;
  final String message;

  const StatusExportResult({required this.ok, required this.message});
}

class StatusExportService {
  static const String albumName = 'Status Saver';
  static const String _exportedFilesKey = 'gallery_exported_statuses_v1';

  final FlutterSecureStorage _secureStorage;
  final WhatsAppTargetService _whatsAppTargetService = WhatsAppTargetService();

  StatusExportService({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<StatusExportResult> postPreviewToWhatsApp(
    GlobalKey boundaryKey, {
    required WhatsAppTarget target,
    double pixelRatio = 3,
  }) async {
    File? file;
    try {
      file = await _captureToTempFile(boundaryKey, pixelRatio: pixelRatio);
    } catch (error, stackTrace) {
      debugPrint('Could not capture status image: $error\n$stackTrace');
      return StatusExportResult(
        ok: false,
        message: 'Could not prepare the status image.',
      );
    }

    if (file == null) {
      return const StatusExportResult(
        ok: false,
        message: 'Could not capture the status. Try again.',
      );
    }

    try {
      final exists = await file.exists();
      final size = exists ? await file.length() : 0;
      debugPrint(
        'Prepared WhatsApp status image: '
        'path=${file.path}, exists=$exists, sizeBytes=$size',
      );
      if (!exists || size <= 0) {
        return const StatusExportResult(
          ok: false,
          message: 'Could not prepare the status image.',
        );
      }

      debugPrint(
        'Requesting WhatsApp share: '
        'package=${target.packageName}, mimeType=image/png',
      );
      await _whatsAppTargetService.shareFileToTarget(
        packageName: target.packageName,
        filePath: file.path,
        mimeType: 'image/png',
      );
      return StatusExportResult(
        ok: true,
        message: 'Opened ${target.name}. Choose My Status to continue.',
      );
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'WhatsApp share failed: code=${error.code}, '
        'message=${error.message}, details=${error.details}\n$stackTrace',
      );
      return StatusExportResult(
        ok: false,
        message: _whatsAppErrorMessage(error),
      );
    } catch (error, stackTrace) {
      debugPrint('Could not hand off status image: $error\n$stackTrace');
      return const StatusExportResult(
        ok: false,
        message: 'Could not share the status image.',
      );
    }
  }

  Future<StatusExportResult> saveStatus(StatusItem item) async {
    try {
      final file = File(item.path);
      if (!await file.exists() || await file.length() == 0) {
        return const StatusExportResult(
          ok: false,
          message: 'This status is no longer available.',
        );
      }

      final fingerprint = await _fileFingerprint(file);
      try {
        if ((await _readExportedFiles()).contains(fingerprint)) {
          return const StatusExportResult(
            ok: true,
            message: 'Already saved to Gallery',
          );
        }
      } catch (error, stackTrace) {
        debugPrint(
          'Could not check previous gallery saves: $error\n$stackTrace',
        );
      }

      var hasPermission = await Gal.hasPermission(toAlbum: true);
      if (!hasPermission) {
        hasPermission = await Gal.requestPermission(toAlbum: true);
      }
      if (!hasPermission) {
        return const StatusExportResult(
          ok: false,
          message: 'Gallery permission was denied.',
        );
      }

      if (item.type == MediaType.photo) {
        await Gal.putImage(item.path, album: albumName);
      } else {
        await Gal.putVideo(item.path, album: albumName);
      }

      try {
        await _rememberExportedFile(fingerprint);
      } catch (error, stackTrace) {
        debugPrint('Could not record gallery save: $error\n$stackTrace');
      }
      return const StatusExportResult(ok: true, message: 'Saved to gallery');
    } on GalException catch (error) {
      return StatusExportResult(ok: false, message: _galMessage(error));
    } catch (error, stackTrace) {
      debugPrint('Could not save status to gallery: $error\n$stackTrace');
      return const StatusExportResult(
        ok: false,
        message: 'Could not save this status.',
      );
    }
  }

  Future<StatusExportResult> shareStatus(StatusItem item) async {
    try {
      final file = File(item.path);
      if (!await file.exists() || await file.length() == 0) {
        return const StatusExportResult(
          ok: false,
          message: 'This status is no longer available.',
        );
      }

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              item.path,
              mimeType: item.type == MediaType.photo ? 'image/*' : 'video/*',
              name: item.fileName,
            ),
          ],
          title: 'Share status',
        ),
      );
      if (result.status == ShareResultStatus.dismissed) {
        return const StatusExportResult(ok: false, message: 'Share cancelled');
      }
      return const StatusExportResult(ok: true, message: 'Ready to share');
    } catch (error, stackTrace) {
      debugPrint('Could not share status: $error\n$stackTrace');
      return const StatusExportResult(
        ok: false,
        message: 'Could not share this status.',
      );
    }
  }

  Future<StatusExportResult> savePreview(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    try {
      final file = await _captureToTempFile(
        boundaryKey,
        pixelRatio: pixelRatio,
      );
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
  }) async {
    try {
      final file = await _captureToTempFile(
        boundaryKey,
        pixelRatio: pixelRatio,
      );
      if (file == null) {
        return const StatusExportResult(
          ok: false,
          message: 'Could not capture the status. Try again.',
        );
      }

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png', name: 'status.png')],
          title: 'Share status',
          sharePositionOrigin: shareOrigin,
        ),
      );

      if (result.status == ShareResultStatus.dismissed) {
        return const StatusExportResult(ok: false, message: 'Share cancelled');
      }

      return const StatusExportResult(ok: true, message: 'Ready to share');
    } catch (_) {
      return const StatusExportResult(
        ok: false,
        message: 'Could not share the status.',
      );
    }
  }

  Future<File?> _captureToTempFile(
    GlobalKey boundaryKey, {
    required double pixelRatio,
  }) async {
    final bytes = await _capturePng(boundaryKey, pixelRatio: pixelRatio);
    if (bytes == null || bytes.isEmpty) return null;

    final tempDir = await getTemporaryDirectory();
    final dir = Directory('${tempDir.path}/status_export');
    await dir.create(recursive: true);
    final file = File(
      '${dir.path}/status_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    final exists = await file.exists();
    final size = exists ? await file.length() : 0;
    debugPrint(
      'Wrote status image: path=${file.path}, '
      'exists=$exists, sizeBytes=$size',
    );
    if (!exists || size <= 0) {
      throw FileSystemException('Captured status image is empty.', file.path);
    }
    return file;
  }

  Future<List<int>?> _capturePng(
    GlobalKey boundaryKey, {
    required double pixelRatio,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) return null;

    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return null;
    final object = context.findRenderObject();
    if (object is! RenderRepaintBoundary) return null;

    if (object.debugNeedsPaint) {
      await WidgetsBinding.instance.endOfFrame;
      if (!context.mounted) return null;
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

  String _whatsAppErrorMessage(PlatformException error) {
    debugPrint('WhatsApp Error Code: ${error.code}');
    debugPrint('WhatsApp Error Message: ${error.message}');

    switch (error.code) {
      case 'APP_NOT_INSTALLED':
        return 'WhatsApp is not installed.';

      case 'PACKAGE_CHECK_FAILED':
        return 'Could not check installed WhatsApp apps.';

      case 'FILE_NOT_FOUND':
        return 'Status image file was not found.';

      case 'NO_HANDLER':
        return 'WhatsApp cannot receive this image.';

      case 'SECURITY_ERROR':
        return 'Permission denied while sharing the image.';

      case 'INVALID_FILE':
        return 'Invalid status image file.';

      case 'FILE_ERROR':
        return 'Could not access the status image.';

      case 'UNSUPPORTED_PACKAGE':
        return 'Unsupported WhatsApp application.';

      case 'INVALID_ARGUMENT':
      case 'INVALID_MEDIA':
        return 'Invalid image or sharing information.';

      case 'SHARE_FAILED':
        return 'Could not hand off the image to WhatsApp.';

      default:
        return 'Could not share the status (error ${error.code}).';
    }
  }

  Future<String> _fileFingerprint(File file) async {
    final stat = await file.stat();
    return '${file.absolute.path}|${stat.size}|'
        '${stat.modified.microsecondsSinceEpoch}';
  }

  Future<Set<String>> _readExportedFiles() async {
    final raw = await _secureStorage.read(key: _exportedFilesKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Gallery save index must contain a list.');
    }
    return decoded.whereType<String>().toSet();
  }

  Future<void> _rememberExportedFile(String fingerprint) async {
    final exportedFiles = await _readExportedFiles();
    exportedFiles
      ..remove(fingerprint)
      ..add(fingerprint);

    const maxRememberedFiles = 500;
    final recentFiles = exportedFiles.toList();
    if (recentFiles.length > maxRememberedFiles) {
      recentFiles.removeRange(0, recentFiles.length - maxRememberedFiles);
    }

    await _secureStorage.write(
      key: _exportedFilesKey,
      value: jsonEncode(recentFiles),
    );
  }
}
