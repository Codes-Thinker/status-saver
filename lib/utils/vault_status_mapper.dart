import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/models/status_item.dart';

StatusItem vaultItemToStatusItem(VaultMediaItem item, {bool isInVault = true}) {
  return StatusItem(
    id: item.sourceStatusId ?? 'vault-${item.id}',
    fileName: item.fileName,
    path: item.filePath,
    sourcePath: item.sourceStatusId ?? item.filePath,
    type: item.type == VaultMediaType.video ? MediaType.video : MediaType.photo,
    source: item.source ?? StatusSource.whatsapp,
    date:
        item.statusDate ??
        item.addedAt.toLocal().toIso8601String().split('T').first,
    size: '${item.sizeBytes} B',
    isSaved: true,
    isFavorite: item.isFavorite,
    isInVault: isInVault,
  );
}
