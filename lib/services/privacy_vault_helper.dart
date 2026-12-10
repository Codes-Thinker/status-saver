import 'package:flutter/foundation.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';

class VaultActionResult {
  final bool succeeded;
  final String message;

  const VaultActionResult({required this.succeeded, required this.message});
}

class PrivacyVaultHelper {
  final VaultService vaultService;
  final SavedStatusService _savedStatusService;

  PrivacyVaultHelper({
    required this.vaultService,
    SavedStatusService? savedStatusService,
  }) : _savedStatusService =
           savedStatusService ??
           SavedStatusService(supportDirectory: vaultService.supportDirectory);

  Future<List<VaultMediaItem>> loadItems() {
    return vaultService.loadVaultItems();
  }

  /// Moves an item out of the Private Vault back into Saved Media
  /// instead of exporting directly to the device Gallery.
  Future<VaultActionResult> moveOutToSavedMedia(VaultMediaItem item) async {
    try {
      final status = vaultItemToStatusItem(item, isInVault: false);
      final savedStatus = await _savedStatusService.saveStatus(
        status,
        isSaved: true,
        isFavorite: item.isFavorite,
      );
      if (savedStatus == null) {
        throw StateError('Saved Media did not return the restored item.');
      }

      // Keep the Vault copy until the Saved Media file and index are persisted.
      await vaultService.deleteVaultItem(item.id);
      return const VaultActionResult(
        succeeded: true,
        message: 'Moved to Saved Media',
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Could not move Vault media to Saved Media: $error\n$stackTrace',
      );
      return const VaultActionResult(
        succeeded: false,
        message: 'Could not move this item to Saved Media.',
      );
    }
  }

  Future<VaultActionResult> deleteItem(VaultMediaItem item) async {
    try {
      await vaultService.deleteVaultItem(item.id);
      return const VaultActionResult(
        succeeded: true,
        message: 'Deleted from Private Vault',
      );
    } catch (error, stackTrace) {
      debugPrint('Could not delete Vault media: $error\n$stackTrace');
      return const VaultActionResult(
        succeeded: false,
        message: 'Could not delete this Vault item.',
      );
    }
  }
}
