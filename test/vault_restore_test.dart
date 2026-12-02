import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';

void main() {
  test(
    'vaulting removes an item from Saved Media and restores it there',
    () async {
      final supportDirectory = await Directory.systemTemp.createTemp(
        'status_vault_test_',
      );
      addTearDown(() async {
        if (await supportDirectory.exists()) {
          await supportDirectory.delete(recursive: true);
        }
      });

      final source = File('${supportDirectory.path}/status.jpg');
      await source.writeAsBytes([1, 2, 3]);
      final vaultService = VaultService(supportDirectory: supportDirectory);
      final provider = StatusProvider(
        vaultService: vaultService,
        appStorageService: _AutoSaveOffStorageService(),
        savedStatusService: SavedStatusService(
          supportDirectory: supportDirectory,
        ),
      );
      addTearDown(provider.dispose);

      final status = StatusItem(
        id: 'status-1',
        fileName: 'status.jpg',
        path: source.path,
        type: MediaType.photo,
        source: StatusSource.whatsappBusiness,
        date: 'Today',
        size: '3 B',
        isFavorite: true,
      );
      provider.setSourceItems(StatusSource.whatsappBusiness, [status]);

      await provider.moveToVault(status.id);

      expect(provider.getSavedByType(MediaType.photo), isEmpty);
      expect(await source.exists(), isTrue);
      final vaultItems = await vaultService.loadVaultItems();
      expect(vaultItems, hasLength(1));
      expect(vaultItems.single.sourceStatusId, status.id);
      final reopenedVaultItems = await VaultService(
        supportDirectory: supportDirectory,
      ).loadVaultItems();
      expect(reopenedVaultItems, hasLength(1));
      expect(reopenedVaultItems.single.id, vaultItems.single.id);

      final restored = await vaultService.restoreVaultItem(
        vaultItems.single.id,
      );
      await provider.restoreFromVault(
        vaultItemToStatusItem(restored, isInVault: false),
      );

      final savedItems = provider.getSavedByType(MediaType.photo);
      expect(savedItems, hasLength(1));
      expect(savedItems.single.path, isNot(source.path));
      expect(await File(savedItems.single.path).exists(), isTrue);
      expect(savedItems.single.source, StatusSource.whatsappBusiness);
      expect(savedItems.single.isFavorite, isTrue);
      expect(await vaultService.loadVaultItems(), isEmpty);
    },
  );
}

class _AutoSaveOffStorageService extends AppStorageService {
  @override
  Future<bool> getAutoSaveEnabled() async => false;
}
