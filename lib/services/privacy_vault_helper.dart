import 'package:flutter/foundation.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';

class VaultActionResult {
  final bool succeeded;
  final String message;

  const VaultActionResult({required this.succeeded, required this.message});
}

class PrivacyVaultHelper {
  final VaultService vaultService;
  final StatusExportService _statusExportService;

  PrivacyVaultHelper({
    required this.vaultService,
    StatusExportService? statusExportService,
  }) : _statusExportService = statusExportService ?? StatusExportService();

  Future<List<VaultMediaItem>> loadItems() {
    return vaultService.loadVaultItems();
  }

  Future<VaultActionResult> moveOutToGallery(VaultMediaItem item) async {
    var gallerySaved = false;
    try {
      final result = await _statusExportService.saveStatus(
        vaultItemToStatusItem(item),
      );
      if (!result.ok) {
        return VaultActionResult(succeeded: false, message: result.message);
      }

      gallerySaved = true;
      await vaultService.deleteVaultItem(item.id);
      return const VaultActionResult(
        succeeded: true,
        message: 'Moved to Gallery',
      );
    } catch (error, stackTrace) {
      debugPrint('Could not move Vault media out: $error\n$stackTrace');
      return VaultActionResult(
        succeeded: false,
        message: gallerySaved
            ? 'Saved to Gallery, but could not remove the Vault copy.'
            : 'Could not move this item to Gallery.',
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
