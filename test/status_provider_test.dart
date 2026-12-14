import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';

void main() {
  test('clearing saved media preserves favorites and vault items', () async {
    final root = await Directory.systemTemp.createTemp('status_provider_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final provider = StatusProvider(
      savedStatusService: SavedStatusService(supportDirectory: root),
    );
    final saved = StatusItem(
      id: 'saved',
      fileName: 'saved.jpg',
      path: '/saved.jpg',
      type: MediaType.photo,
      source: StatusSource.whatsapp,
      date: '',
      size: '',
      isSaved: true,
      isFavorite: true,
    );
    final vaulted = StatusItem(
      id: 'vaulted',
      fileName: 'vaulted.jpg',
      path: '/vaulted.jpg',
      type: MediaType.photo,
      source: StatusSource.whatsapp,
      date: '',
      size: '',
      isSaved: true,
      isInVault: true,
    );
    provider.setSourceItems(StatusSource.whatsapp, [saved, vaulted]);

    await provider.clearSavedStatuses();

    expect(saved.isSaved, isFalse);
    expect(saved.isFavorite, isTrue);
    expect(vaulted.isSaved, isTrue);
    expect(vaulted.isInVault, isTrue);
    provider.dispose();
  });

  test(
    'saving a status adds it to Saved Media without exporting to Gallery',
    () async {
      final root = await Directory.systemTemp.createTemp('status_save_test_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final source = File('${root.path}/status.jpg');
      await source.writeAsBytes([1, 2, 3]);
      final exporter = _RecordingStatusExportService();
      final provider = StatusProvider(
        savedStatusService: SavedStatusService(supportDirectory: root),
        statusExportService: exporter,
      );
      final item = StatusItem(
        id: source.path,
        fileName: 'status.jpg',
        path: source.path,
        type: MediaType.photo,
        source: StatusSource.whatsapp,
        date: '',
        size: '',
      );
      provider.setSourceItems(StatusSource.whatsapp, [item]);

      final result = await provider.saveStatus(item.id);

      expect(result.ok, isTrue);
      expect(result.message, 'Saved to Saved Media');
      expect(item.isSaved, isTrue);
      expect(exporter.savedItems, isEmpty);
      provider.dispose();
    },
  );

  test('favoriting persists the media without marking it as saved', () async {
    final root = await Directory.systemTemp.createTemp('status_favorite_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final source = File('${root.path}/status.jpg');
    await source.writeAsBytes([1, 2, 3]);
    final provider = StatusProvider(
      savedStatusService: SavedStatusService(supportDirectory: root),
    );
    final item = StatusItem(
      id: source.path,
      fileName: 'status.jpg',
      path: source.path,
      type: MediaType.photo,
      source: StatusSource.whatsapp,
      date: '',
      size: '',
    );
    provider.setSourceItems(StatusSource.whatsapp, [item]);

    await provider.toggleFavorite(item.id);

    expect(item.isFavorite, isTrue);
    expect(item.isSaved, isFalse);
    expect(await File(item.path).exists(), isTrue);
    provider.dispose();
  });

  test(
    'selected statuses export to Gallery when auto-save is enabled',
    () async {
      final exporter = _RecordingStatusExportService();
      final root = await Directory.systemTemp.createTemp('status_batch_test_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final source = File('${root.path}/status.jpg');
      await source.writeAsBytes([1, 2, 3]);
      final provider = StatusProvider(
        appStorageService: _AutoSaveSettingsService(true),
        savedStatusService: SavedStatusService(supportDirectory: root),
        statusExportService: exporter,
      );
      final item = StatusItem(
        id: source.path,
        fileName: 'status.jpg',
        path: source.path,
        type: MediaType.photo,
        source: StatusSource.whatsapp,
        date: '',
        size: '',
      );
      provider.setSourceItems(StatusSource.whatsapp, [item]);
      provider.toggleSelection(item.id);

      final result = await provider.saveSelectedStatuses();

      expect(result.galleryFailures, 0);
      expect(result.saveFailures, 0);
      expect(result.savedCount, 1);
      expect(exporter.savedItems, [item]);
      expect(item.isSaved, isTrue);
      provider.dispose();
    },
  );

  test(
    'saved media and favorites load after creating a new provider',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'status_restart_test_',
      );
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final savedSource = File('${root.path}/saved.jpg');
      final favoriteSource = File('${root.path}/favorite.jpg');
      await savedSource.writeAsBytes([1, 2, 3]);
      await favoriteSource.writeAsBytes([4, 5, 6]);
      final storage = SavedStatusService(supportDirectory: root);
      final firstProvider = StatusProvider(
        savedStatusService: storage,
        statusExportService: _RecordingStatusExportService(),
      );
      final savedItem = StatusItem(
        id: savedSource.path,
        fileName: 'saved.jpg',
        path: savedSource.path,
        type: MediaType.photo,
        source: StatusSource.whatsapp,
        date: '',
        size: '3 B',
      );
      final favoriteItem = StatusItem(
        id: favoriteSource.path,
        fileName: 'favorite.jpg',
        path: favoriteSource.path,
        type: MediaType.photo,
        source: StatusSource.whatsapp,
        date: '',
        size: '3 B',
      );
      firstProvider.setSourceItems(StatusSource.whatsapp, [
        savedItem,
        favoriteItem,
      ]);
      await firstProvider.saveStatus(savedItem.id);
      await firstProvider.toggleFavorite(favoriteItem.id);
      final savedPath = savedItem.path;
      final favoritePath = favoriteItem.path;
      await savedSource.delete();
      await favoriteSource.delete();
      firstProvider.dispose();

      final restartedProvider = StatusProvider(
        savedStatusService: SavedStatusService(supportDirectory: root),
      );
      await restartedProvider.initialize();

      final savedItems = restartedProvider.getSavedByType(MediaType.photo);
      expect(savedItems, hasLength(1));
      expect(savedItems.single.id, savedItem.id);
      expect(savedItems.single.path, savedPath);
      expect(await File(savedItems.single.path).exists(), isTrue);
      expect(restartedProvider.favoriteStatuses, hasLength(1));
      expect(restartedProvider.favoriteStatuses.single.id, favoriteItem.id);
      expect(restartedProvider.favoriteStatuses.single.path, favoritePath);
      expect(await File(favoritePath).exists(), isTrue);

      await restartedProvider.clearSavedStatuses();
      expect(restartedProvider.getSavedByType(MediaType.photo), isEmpty);
      expect(restartedProvider.favoriteStatuses, hasLength(1));
      expect(restartedProvider.favoriteStatuses.single.path, favoritePath);
      expect(await File(favoritePath).exists(), isTrue);
      restartedProvider.dispose();
    },
  );
}

class _AutoSaveSettingsService extends AppStorageService {
  final bool enabled;

  _AutoSaveSettingsService(this.enabled);

  @override
  Future<bool> getAutoSaveEnabled() async => enabled;
}

class _RecordingStatusExportService extends StatusExportService {
  final List<StatusItem> savedItems = [];

  @override
  Future<StatusExportResult> saveStatus(StatusItem item) async {
    savedItems.add(item);
    return const StatusExportResult(ok: true, message: 'Saved');
  }
}
