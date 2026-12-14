import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/auto_save_service.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_service.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/services/whatsapp_status_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('filters selected media and skips already auto-saved files', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp('auto_save_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final photo = File('${root.path}/photo.jpg')..writeAsBytesSync([1, 2]);
    final video = File('${root.path}/video.mp4')..writeAsBytesSync([3, 4]);
    final exporter = _RecordingExporter();
    final settings = AutoSaveSettingsService(preferences: preferences);
    await settings.saveSettings(
      const AutoSaveSettings(
        autoSaveEnabled: true,
        saveDestination: AutoSaveDestination.gallery,
        autoSaveMediaType: AutoSaveMediaType.photos,
      ),
    );
    final service = AutoSaveService(
      settingsService: settings,
      statusExportService: exporter,
    );

    final firstRun = await service.saveStatuses([
      _status(photo, MediaType.photo),
      _status(video, MediaType.video),
    ]);
    final secondRun = await service.saveStatuses([
      _status(photo, MediaType.photo),
    ]);
    await photo.writeAsBytes([1, 2, 3, 4]);
    await photo.setLastModified(DateTime.now().add(const Duration(seconds: 1)));
    final thirdRun = await service.saveStatuses([
      _status(photo, MediaType.photo),
    ]);

    expect(firstRun.savedCount, 1);
    expect(firstRun.failedCount, 0);
    expect(secondRun.savedCount, 0);
    expect(thirdRun.savedCount, 0);
    expect(exporter.savedPaths, [photo.path]);
  });

  test(
    'skips a previously saved status found through a different path',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final root = await Directory.systemTemp.createTemp(
        'auto_save_duplicate_path_test_',
      );
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final firstFile = File('${root.path}/whatsapp/status.jpg');
      final secondFile = File('${root.path}/android_media/status.jpg');
      await firstFile.parent.create(recursive: true);
      await secondFile.parent.create(recursive: true);
      await firstFile.writeAsBytes([1, 2, 3]);
      await secondFile.writeAsBytes([1, 2, 3]);
      final timestamp = DateTime(2026, 1, 1);
      await firstFile.setLastModified(timestamp);
      await secondFile.setLastModified(timestamp);

      final exporter = _RecordingExporter();
      final settings = AutoSaveSettingsService(preferences: preferences);
      await settings.saveSettings(
        const AutoSaveSettings(autoSaveEnabled: true),
      );
      final firstService = AutoSaveService(
        settingsService: settings,
        statusExportService: exporter,
      );
      final secondService = AutoSaveService(
        settingsService: settings,
        statusExportService: exporter,
      );

      final firstRun = await firstService.saveStatuses([
        _status(firstFile, MediaType.photo),
      ]);
      final secondRun = await secondService.saveStatuses([
        _status(secondFile, MediaType.photo),
      ]);

      expect(firstRun.savedCount, 1);
      expect(secondRun.savedCount, 0);
      expect(exporter.savedPaths, [firstFile.path]);
    },
  );

  test('recognizes auto-saved identifiers from the previous format', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp(
      'auto_save_legacy_id_test_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final photo = File('${root.path}/photo.jpg')..writeAsBytesSync([1, 2]);
    final settings = AutoSaveSettingsService(preferences: preferences);
    final stat = await photo.stat();
    await settings.addAutoSavedIdentifier(
      '${StatusSource.whatsapp.name}|${photo.absolute.path}|'
      '${stat.size}|${stat.modified.microsecondsSinceEpoch}',
    );
    await settings.saveSettings(const AutoSaveSettings(autoSaveEnabled: true));
    final exporter = _RecordingExporter();
    final service = AutoSaveService(
      settingsService: settings,
      statusExportService: exporter,
    );

    final result = await service.saveStatuses([
      _status(photo, MediaType.photo),
    ]);

    expect(result.savedCount, 0);
    expect(result.failedCount, 0);
    expect(exporter.savedPaths, isEmpty);
  });

  test('does nothing when auto-save is disabled', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp(
      'auto_save_disabled_test_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final photo = File('${root.path}/photo.jpg')..writeAsBytesSync([1]);
    final exporter = _RecordingExporter();
    final service = AutoSaveService(
      settingsService: AutoSaveSettingsService(preferences: preferences),
      statusExportService: exporter,
    );

    final result = await service.saveStatuses([
      _status(photo, MediaType.photo),
    ]);

    expect(result.savedCount, 0);
    expect(result.failedCount, 0);
    expect(exporter.savedPaths, isEmpty);
  });

  test('scans both WhatsApp sources when auto-save runs on app open', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp(
      'auto_save_app_open_test_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final photo = File('${root.path}/photo.jpg')..writeAsBytesSync([1]);
    final businessVideo = File('${root.path}/business.mp4')
      ..writeAsBytesSync([2]);
    final exporter = _RecordingExporter();
    final settings = AutoSaveSettingsService(preferences: preferences);
    await settings.saveSettings(const AutoSaveSettings(autoSaveEnabled: true));
    final service = AutoSaveService(
      settingsService: settings,
      statusExportService: exporter,
      whatsAppStatusService: _FakeWhatsAppStatusService({
        StatusSource.whatsapp: [_status(photo, MediaType.photo)],
        StatusSource.whatsappBusiness: [
          _status(businessVideo, MediaType.video),
        ],
      }),
    );

    final result = await service.saveStatusesOnAppOpen();

    expect(result.savedCount, 2);
    expect(exporter.savedPaths, [photo.path, businessVideo.path]);
  });

  test('serializes overlapping refresh saves to avoid duplicates', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp(
      'auto_save_overlap_test_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final photo = File('${root.path}/photo.jpg')..writeAsBytesSync([1]);
    final exporter = _DelayedRecordingExporter();
    final settings = AutoSaveSettingsService(preferences: preferences);
    await settings.saveSettings(const AutoSaveSettings(autoSaveEnabled: true));
    final service = AutoSaveService(
      settingsService: settings,
      statusExportService: exporter,
    );
    final status = _status(photo, MediaType.photo);

    final results = await Future.wait([
      service.saveStatuses([status]),
      service.saveStatuses([status]),
    ]);

    expect(
      results.map((result) => result.savedCount).reduce((a, b) => a + b),
      1,
    );
    expect(exporter.savedPaths, [photo.path]);
  });

  test('continues past failed files and does not mark them as saved', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp('auto_save_retry_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final first = File('${root.path}/first.jpg')..writeAsBytesSync([1]);
    final second = File('${root.path}/second.jpg')..writeAsBytesSync([2]);
    final exporter = _RecordingExporter()..failedPaths.add(first.path);
    final settings = AutoSaveSettingsService(preferences: preferences);
    await settings.saveSettings(const AutoSaveSettings(autoSaveEnabled: true));
    final service = AutoSaveService(
      settingsService: settings,
      statusExportService: exporter,
    );

    final failedRun = await service.saveStatuses([
      _status(first, MediaType.photo),
      _status(second, MediaType.photo),
    ]);
    exporter.failedPaths.clear();
    final retryRun = await service.saveStatuses([
      _status(first, MediaType.photo),
    ]);

    expect(failedRun.savedCount, 1);
    expect(failedRun.failedCount, 1);
    expect(retryRun.savedCount, 1);
    expect(retryRun.failedCount, 0);
  });

  test(
    'saves to the private Vault and avoids duplicate Vault entries',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final root = await Directory.systemTemp.createTemp('auto_save_vault_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final photo = File('${root.path}/private.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      final settings = AutoSaveSettingsService(preferences: preferences);
      await settings.saveSettings(
        const AutoSaveSettings(
          autoSaveEnabled: true,
          saveDestination: AutoSaveDestination.privateFolder,
        ),
      );
      final vault = VaultService(supportDirectory: root);
      final service = AutoSaveService(
        settingsService: settings,
        vaultService: vault,
      );
      final status = _status(photo, MediaType.photo);

      final firstRun = await service.saveStatuses([status]);
      final secondRun = await service.saveStatuses([status]);
      await photo.writeAsBytes([1, 2, 3, 4]);
      await photo.setLastModified(
        DateTime.now().add(const Duration(seconds: 1)),
      );
      final thirdRun = await service.saveStatuses([status]);

      expect(firstRun.savedCount, 1);
      expect(secondRun.savedCount, 0);
      expect(thirdRun.savedCount, 0);
      expect(await vault.loadVaultItems(), hasLength(1));
    },
  );
}

StatusItem _status(File file, MediaType type) {
  return StatusItem(
    id: file.path,
    fileName: file.uri.pathSegments.last,
    path: file.path,
    type: type,
    source: StatusSource.whatsapp,
    date: '',
    size: '',
  );
}

class _RecordingExporter extends StatusExportService {
  final List<String> savedPaths = [];
  final Set<String> failedPaths = {};

  @override
  Future<StatusExportResult> saveStatus(StatusItem item) async {
    if (failedPaths.contains(item.path)) {
      return const StatusExportResult(ok: false, message: 'Save failed');
    }
    savedPaths.add(item.path);
    return const StatusExportResult(ok: true, message: 'Saved');
  }
}

class _DelayedRecordingExporter extends _RecordingExporter {
  @override
  Future<StatusExportResult> saveStatus(StatusItem item) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return super.saveStatus(item);
  }
}

class _FakeWhatsAppStatusService extends WhatsAppStatusService {
  final Map<StatusSource, List<StatusItem>> statusesBySource;

  _FakeWhatsAppStatusService(this.statusesBySource);

  @override
  Future<StatusFolderResult> load(StatusSource source) async {
    return StatusFolderResult(
      items: statusesBySource[source] ?? const [],
      access: StatusAccess.granted,
    );
  }
}
