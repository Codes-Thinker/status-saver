import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';

class StorageUsage {
  final int cacheBytes;
  final int savedMediaBytes;

  const StorageUsage({required this.cacheBytes, required this.savedMediaBytes});

  int get totalBytes => cacheBytes + savedMediaBytes;

  static const empty = StorageUsage(cacheBytes: 0, savedMediaBytes: 0);
}

class AppStorageService {
  final AutoSaveSettingsService _autoSaveSettingsService;
  final Directory? cacheDirectory;
  final Directory? savedMediaDirectory;

  AppStorageService({
    FlutterSecureStorage? secureStorage,
    AutoSaveSettingsService? autoSaveSettingsService,
    this.cacheDirectory,
    this.savedMediaDirectory,
  }) : _autoSaveSettingsService =
           autoSaveSettingsService ??
           AutoSaveSettingsService(
             legacySecureStorage: secureStorage ?? const FlutterSecureStorage(),
           );

  Future<bool> getAutoSaveEnabled() async {
    final settings = await _autoSaveSettingsService.loadSettings();
    return settings.autoSaveEnabled;
  }

  Future<void> setAutoSaveEnabled(bool enabled) async {
    final settings = await _autoSaveSettingsService.loadSettings();
    await _autoSaveSettingsService.saveSettings(
      settings.copyWith(autoSaveEnabled: enabled),
    );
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
