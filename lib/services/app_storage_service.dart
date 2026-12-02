import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

class StorageUsage {
  final int cacheBytes;
  final int savedMediaBytes;

  const StorageUsage({required this.cacheBytes, required this.savedMediaBytes});

  int get totalBytes => cacheBytes + savedMediaBytes;

  static const empty = StorageUsage(cacheBytes: 0, savedMediaBytes: 0);
}

class AppStorageService {
  static const String _autoSaveKey = 'settings_auto_save_to_gallery_v1';

  final FlutterSecureStorage _secureStorage;
  final Directory? cacheDirectory;
  final Directory? savedMediaDirectory;

  AppStorageService({
    FlutterSecureStorage? secureStorage,
    this.cacheDirectory,
    this.savedMediaDirectory,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<bool> getAutoSaveEnabled() async {
    final value = await _secureStorage.read(key: _autoSaveKey);
    if (value == null) return true;
    if (value == 'true') return true;
    if (value == 'false') return false;
    throw const FormatException('Stored auto-save setting is invalid.');
  }

  Future<void> setAutoSaveEnabled(bool enabled) {
    return _secureStorage.write(key: _autoSaveKey, value: enabled.toString());
  }

  Future<StorageUsage> getStorageUsage() async {
    final cache = await _getCacheDirectory();
    final savedMedia = await _getSavedMediaDirectory();
    return StorageUsage(
      cacheBytes: await _directorySize(cache),
      savedMediaBytes: await _directorySize(savedMedia),
    );
  }

  Future<void> clearCache() async {
    await _clearDirectoryContents(await _getCacheDirectory());
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Future<Directory> _getCacheDirectory() async {
    return cacheDirectory ?? await getTemporaryDirectory();
  }

  Future<Directory> _getSavedMediaDirectory() async {
    if (savedMediaDirectory != null) return savedMediaDirectory!;
    final supportDirectory = await getApplicationSupportDirectory();
    return Directory('${supportDirectory.path}/saved_status_media');
  }

  Future<int> _directorySize(Directory directory) async {
    if (!await directory.exists()) return 0;

    var totalBytes = 0;
    await for (final entry in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entry is File) {
        totalBytes += await entry.length();
      }
    }
    return totalBytes;
  }

  Future<void> _clearDirectoryContents(Directory directory) async {
    if (!await directory.exists()) return;

    await for (final entry in directory.list(followLinks: false)) {
      if (entry is Link) {
        await entry.delete();
      } else {
        await entry.delete(recursive: true);
      }
    }
  }
}
