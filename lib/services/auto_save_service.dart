import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/services/whatsapp_status_service.dart';

class AutoSaveRunResult {
  final int savedCount;
  final int failedCount;

  const AutoSaveRunResult({
    required this.savedCount,
    required this.failedCount,
  });
}

class AutoSaveService {
  final AutoSaveSettingsService _settingsService;
  final StatusExportService _statusExportService;
  final VaultService _vaultService;
  final WhatsAppStatusService _whatsAppStatusService;
  Future<void> _saveQueue = Future<void>.value();

  AutoSaveService({
    AutoSaveSettingsService? settingsService,
    StatusExportService? statusExportService,
    VaultService? vaultService,
    WhatsAppStatusService? whatsAppStatusService,
  }) : _settingsService = settingsService ?? AutoSaveSettingsService(),
       _statusExportService = statusExportService ?? StatusExportService(),
       _vaultService = vaultService ?? VaultService(),
       _whatsAppStatusService =
           whatsAppStatusService ?? WhatsAppStatusService();

  Future<AutoSaveRunResult> saveStatuses(List<StatusItem> statuses) {
    final statusesToSave = List<StatusItem>.of(statuses);
    final run = _saveQueue.then((_) => _saveStatuses(statusesToSave));
    _saveQueue = run.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return run;
  }

  Future<AutoSaveRunResult> saveStatusesOnAppOpen() async {
    final settings = await _settingsService.loadSettings();
    if (!settings.autoSaveEnabled) {
      return const AutoSaveRunResult(savedCount: 0, failedCount: 0);
    }

    final statuses = <StatusItem>[];
    for (final source in StatusSource.values) {
      final result = await _whatsAppStatusService.load(source);
      if (result.access == StatusAccess.granted) {
        statuses.addAll(result.items);
      }
    }
    return saveStatuses(statuses);
  }

  Future<AutoSaveRunResult> _saveStatuses(List<StatusItem> statuses) async {
    final settings = await _settingsService.loadSettings();
    if (!settings.autoSaveEnabled) {
      return const AutoSaveRunResult(savedCount: 0, failedCount: 0);
    }

    final alreadySaved = await _settingsService.loadAutoSavedIdentifiers();
    var savedCount = 0;
    var failedCount = 0;

    for (final status in statuses) {
      if (!settings.includes(status.type)) continue;

      try {
        final file = File(status.path);
        if (!await file.exists()) {
          throw const FileSystemException('Status file does not exist.');
        }

        final fileStat = await file.stat();
        if (fileStat.size <= 0) {
          throw const FileSystemException('Status file is empty.');
        }

        final identifier = _identifier(status);
        final fileIdentifier = _fileIdentifier(status, fileStat);
        final legacyPrefix =
            '${status.source.name}|${File(status.path).absolute.path}|';
        if (alreadySaved.contains(identifier) ||
            alreadySaved.contains(fileIdentifier) ||
            alreadySaved.any(
              (savedIdentifier) => savedIdentifier.startsWith(legacyPrefix),
            )) {
          continue;
        }

        await _saveToDestination(status, settings.saveDestination);
        await _settingsService.addAutoSavedIdentifiers([
          identifier,
          fileIdentifier,
        ]);
        alreadySaved
          ..add(identifier)
          ..add(fileIdentifier);
        savedCount++;
      } catch (error, stackTrace) {
        failedCount++;
        debugPrint(
          'Could not auto-save ${status.fileName}: $error\n$stackTrace',
        );
      }
    }

    return AutoSaveRunResult(savedCount: savedCount, failedCount: failedCount);
  }

  Future<void> _saveToDestination(
    StatusItem status,
    AutoSaveDestination destination,
  ) async {
    if (destination == AutoSaveDestination.privateFolder) {
      await _vaultService.addStatusToVault(status);
      return;
    }

    final result = await _statusExportService.saveStatus(status);
    if (!result.ok) throw FileSystemException(result.message);
  }

  String _identifier(StatusItem status) {
    return 'v2|${status.source.name}|${status.id}';
  }

  String _fileIdentifier(StatusItem status, FileStat stat) {
    return 'file-v1|${status.source.name}|'
        '${status.fileName.toLowerCase()}|${stat.size}|'
        '${stat.modified.microsecondsSinceEpoch}';
  }
}
