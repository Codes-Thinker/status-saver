import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/services/privacy_vault_helper.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';

void main() {
  test(
    'Move Out adds the item to Saved Media without exporting to Gallery',
    () async {
      final root = await Directory.systemTemp.createTemp('vault_helper_test_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final source = File('${root.path}/source.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      final vault = VaultService(supportDirectory: root);
      final item = await vault.addStatusToVault(
        _status(source, id: 'status-1'),
      );
      final savedStatusService = SavedStatusService(supportDirectory: root);
      final helper = PrivacyVaultHelper(
        vaultService: vault,
        savedStatusService: savedStatusService,
      );
      final provider = StatusProvider(
        vaultService: vault,
        savedStatusService: savedStatusService,
      );
      addTearDown(provider.dispose);

      final result = await helper.moveOutToSavedMedia(item);
      await provider.refreshSavedStatuses();

      expect(result.succeeded, isTrue);
      expect(result.message, 'Moved to Saved Media');
      expect(await File(item.filePath).exists(), isFalse);
      expect(await source.exists(), isTrue);
      expect(await vault.loadVaultItems(), isEmpty);
      final savedItems = await savedStatusService.loadSavedStatuses();
      expect(savedItems, hasLength(1));
      expect(savedItems.single.isSaved, isTrue);
      expect(savedItems.single.path, isNot(item.filePath));
      expect(await File(savedItems.single.path).exists(), isTrue);
      expect(provider.getSavedByType(MediaType.photo), hasLength(1));
    },
  );

  test('failed Saved Media registration keeps the item in the Vault', () async {
    final root = await Directory.systemTemp.createTemp('vault_helper_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final source = File('${root.path}/source.mp4')..writeAsBytesSync([1, 2, 3]);
    final vault = VaultService(supportDirectory: root);
    final item = await vault.addStatusToVault(
      _status(source, id: 'status-2', type: MediaType.video),
    );
    final helper = PrivacyVaultHelper(
      vaultService: vault,
      savedStatusService: _FailingSavedStatusService(),
    );

    final result = await helper.moveOutToSavedMedia(item);

    expect(result.succeeded, isFalse);
    expect(await File(item.filePath).exists(), isTrue);
    expect(await vault.loadVaultItems(), hasLength(1));
  });

  test('Delete removes only the Vault copy and its index entry', () async {
    final root = await Directory.systemTemp.createTemp('vault_helper_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final source = File('${root.path}/source.jpg')..writeAsBytesSync([1, 2, 3]);
    final vault = VaultService(supportDirectory: root);
    final item = await vault.addStatusToVault(_status(source, id: 'status-3'));
    final helper = PrivacyVaultHelper(vaultService: vault);

    final result = await helper.deleteItem(item);

    expect(result.succeeded, isTrue);
    expect(await File(item.filePath).exists(), isFalse);
    expect(await source.exists(), isTrue);
    expect(await vault.loadVaultItems(), isEmpty);
  });
}

StatusItem _status(
  File file, {
  required String id,
  MediaType type = MediaType.photo,
}) {
  return StatusItem(
    id: id,
    fileName: file.uri.pathSegments.last,
    path: file.path,
    type: type,
    source: StatusSource.whatsapp,
    date: 'Today',
    size: '3 B',
  );
}

class _FailingSavedStatusService extends SavedStatusService {
  @override
  Future<StatusItem?> saveStatus(
    StatusItem item, {
    required bool isSaved,
    required bool isFavorite,
  }) async {
    throw StateError('Saved Media registration failed.');
  }
}
