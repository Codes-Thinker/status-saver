import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';

void main() {
  test('saved media and favorites reload from app-owned copies', () async {
    final root = await Directory.systemTemp.createTemp('saved_status_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final source = File('${root.path}/status.jpg');
    await source.writeAsBytes([1, 2, 3]);
    final service = SavedStatusService(supportDirectory: root);
    await service.saveStatus(_status(source), isSaved: true, isFavorite: true);
    await source.delete();

    final loaded = await SavedStatusService(
      supportDirectory: root,
    ).loadSavedStatuses();

    expect(loaded, hasLength(1));
    expect(loaded.single.isSaved, isTrue);
    expect(loaded.single.isFavorite, isTrue);
    expect(await File(loaded.single.path).exists(), isTrue);
  });

  test(
    'clearing saved media retains favorites and does not touch vault files',
    () async {
      final root = await Directory.systemTemp.createTemp('saved_status_test_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final savedSource = File('${root.path}/saved.jpg');
      final favoriteSource = File('${root.path}/favorite.jpg');
      await savedSource.writeAsBytes([1]);
      await favoriteSource.writeAsBytes([2]);
      final vaultDirectory = Directory('${root.path}/privacy_vault_media')
        ..createSync();
      final vaultFile = File('${vaultDirectory.path}/private.jpg');
      await vaultFile.writeAsBytes([3]);

      final service = SavedStatusService(supportDirectory: root);
      final saved = await service.saveStatus(
        _status(savedSource, id: 'saved'),
        isSaved: true,
        isFavorite: false,
      );
      final favorite = await service.saveStatus(
        _status(favoriteSource, id: 'favorite'),
        isSaved: true,
        isFavorite: true,
      );

      await service.clearSavedStatuses();

      expect(saved, isNotNull);
      expect(favorite, isNotNull);
      expect(await File(saved!.path).exists(), isFalse);
      expect(await File(favorite!.path).exists(), isTrue);
      expect(await vaultFile.exists(), isTrue);

      final remaining = await service.loadSavedStatuses();
      expect(remaining, hasLength(1));
      expect(remaining.single.id, 'favorite');
      expect(remaining.single.isSaved, isFalse);
      expect(remaining.single.isFavorite, isTrue);
    },
  );
}

StatusItem _status(File file, {String? id}) {
  return StatusItem(
    id: id ?? file.path,
    fileName: file.uri.pathSegments.last,
    path: file.path,
    type: MediaType.photo,
    source: StatusSource.whatsapp,
    date: '',
    size: '',
  );
}
