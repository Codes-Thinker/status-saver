import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:watsapp_status_sever/models/status_item.dart';

enum StatusAccess { granted, denied, permanentlyDenied, unsupported }

class StatusFolderResult {
  final List<StatusItem> items;
  final StatusAccess access;
  final String? message;

  const StatusFolderResult({
    required this.items,
    required this.access,
    this.message,
  });

  bool get needsPermission =>
      access == StatusAccess.denied ||
      access == StatusAccess.permanentlyDenied;
}

class WhatsAppStatusService {
  static const List<String> _imageExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
  static const List<String> _videoExtensions = ['.mp4', '.mkv', '.3gp', '.webm'];

  static const List<String> _whatsAppFolders = [
    '/storage/emulated/0/WhatsApp/Media/.Statuses',
    '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses',
  ];

  static const List<String> _businessFolders = [
    '/storage/emulated/0/WhatsApp Business/Media/.Statuses',
    '/storage/emulated/0/Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses',
  ];

  final DeviceInfoPlugin _deviceInfo;

  WhatsAppStatusService({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  Future<StatusFolderResult> load(StatusSource source) async {
    final access = await checkAccess();
    if (access != StatusAccess.granted) {
      return StatusFolderResult(
        items: const [],
        access: access,
        message: _accessMessage(access),
      );
    }

    try {
      final items = await _readFolder(source);
      return StatusFolderResult(items: items, access: StatusAccess.granted);
    } catch (_) {
      return const StatusFolderResult(
        items: [],
        access: StatusAccess.granted,
        message: 'Could not read statuses. Try again.',
      );
    }
  }

  Future<StatusAccess> checkAccess() async {
    if (!Platform.isAndroid) return StatusAccess.unsupported;

    final sdk = await _sdkInt();
    final permission = sdk >= 30
        ? Permission.manageExternalStorage
        : Permission.storage;
    final status = await permission.status;
    if (status.isGranted) return StatusAccess.granted;
    if (status.isPermanentlyDenied) return StatusAccess.permanentlyDenied;
    return StatusAccess.denied;
  }

  Future<StatusAccess> requestAccess() async {
    if (!Platform.isAndroid) return StatusAccess.unsupported;

    final sdk = await _sdkInt();
    if (sdk >= 30) {
      final status = await Permission.manageExternalStorage.request();
      return status.isGranted ? StatusAccess.granted : StatusAccess.denied;
    }

    var status = await Permission.storage.status;
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return StatusAccess.permanentlyDenied;
    }

    status = await Permission.storage.request();
    if (status.isGranted) return StatusAccess.granted;
    if (status.isPermanentlyDenied) return StatusAccess.permanentlyDenied;
    return StatusAccess.denied;
  }

  Future<int> _sdkInt() async {
    final info = await _deviceInfo.androidInfo;
    return info.version.sdkInt;
  }

  Future<List<StatusItem>> _readFolder(StatusSource source) async {
    final folders = source == StatusSource.whatsappBusiness
        ? _businessFolders
        : _whatsAppFolders;

    final found = <_StatusFile>[];
    final seenNames = <String>{};

    for (final folderPath in folders) {
      final dir = Directory(folderPath);
      if (!await dir.exists()) continue;

      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;

        final name = entity.uri.pathSegments.last;
        if (name.startsWith('.')) continue;
        if (!seenNames.add(name.toLowerCase())) continue;

        final type = _mediaType(name);
        if (type == null) continue;

        final stat = await entity.stat();
        if (stat.size <= 0) continue;

        found.add(
          _StatusFile(
            path: entity.path,
            name: name,
            type: type,
            modified: stat.modified,
            size: stat.size,
          ),
        );
      }
    }

    found.sort((a, b) => b.modified.compareTo(a.modified));

    return [
      for (final file in found)
        StatusItem(
          id: file.path,
          fileName: file.name,
          path: file.path,
          type: file.type,
          source: source,
          date: _formatDate(file.modified),
          size: _formatSize(file.size),
        ),
    ];
  }

  MediaType? _mediaType(String name) {
    final lower = name.toLowerCase();
    for (final ext in _imageExtensions) {
      if (lower.endsWith(ext)) return MediaType.photo;
    }
    for (final ext in _videoExtensions) {
      if (lower.endsWith(ext)) return MediaType.video;
    }
    return null;
  }

  String _accessMessage(StatusAccess access) {
    switch (access) {
      case StatusAccess.granted:
        return '';
      case StatusAccess.denied:
      case StatusAccess.permanentlyDenied:
        return 'Allow storage access to read WhatsApp statuses.';
      case StatusAccess.unsupported:
        return 'Status folders can be read on Android.';
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _StatusFile {
  final String path;
  final String name;
  final MediaType type;
  final DateTime modified;
  final int size;

  const _StatusFile({
    required this.path,
    required this.name,
    required this.type,
    required this.modified,
    required this.size,
  });
}
