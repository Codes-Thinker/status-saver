import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';

void main() {
  test('measures and clears only the configured app directories', () async {
    final root = await Directory.systemTemp.createTemp('app_storage_test_');
    final cache = Directory('${root.path}/cache')..createSync();
    final saved = Directory('${root.path}/saved_status_media')..createSync();
    final vault = Directory('${root.path}/privacy_vault_media')..createSync();
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    await File('${cache.path}/preview.tmp').writeAsBytes(List.filled(700, 1));
    await File('${saved.path}/saved.jpg').writeAsBytes(List.filled(1500, 1));
    final vaultFile = File('${vault.path}/private.jpg');
    await vaultFile.writeAsBytes([1, 2, 3]);

    final service = AppStorageService(
      cacheDirectory: cache,
      savedMediaDirectory: saved,
    );
    final usage = await service.getStorageUsage();

    expect(usage.cacheBytes, 700);
    expect(usage.savedMediaBytes, 1500);
    expect(usage.totalBytes, 2200);

    await service.clearCache();
    expect(await cache.exists(), isTrue);
    expect(await cache.list().isEmpty, isTrue);
    expect(await File('${saved.path}/saved.jpg').exists(), isTrue);

    await SavedStatusService(supportDirectory: root).clearSavedStatuses();
    expect(await saved.exists(), isTrue);
    expect(await saved.list().isEmpty, isTrue);
    expect(await vaultFile.exists(), isTrue);
  });

  test('formats storage sizes in readable units', () {
    expect(AppStorageService.formatBytes(512), '512 B');
    expect(AppStorageService.formatBytes(1536), '1.5 KB');
    expect(AppStorageService.formatBytes(2 * 1024 * 1024), '2.0 MB');
  });
}
