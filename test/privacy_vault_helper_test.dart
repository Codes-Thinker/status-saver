import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/privacy_vault_helper.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';

void main() {
  test('Move Out saves to Gallery before removing the Vault copy', () async {
    final root = await Directory.systemTemp.createTemp('vault_helper_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final source = File('${root.path}/source.jpg')..writeAsBytesSync([1, 2, 3]);
    final vault = VaultService(supportDirectory: root);
    final item = await vault.addStatusToVault(_status(source, id: 'status-1'));
    final exporter = _RecordingStatusExportService();
    final helper = PrivacyVaultHelper(
      vaultService: vault,
      statusExportService: exporter,
    );

    final result = await helper.moveOutToGallery(item);

    expect(result.succeeded, isTrue);
    expect(exporter.savedPaths, [item.filePath]);
    expect(await File(item.filePath).exists(), isFalse);
    expect(await source.exists(), isTrue);
    expect(await vault.loadVaultItems(), isEmpty);
  });

  test('failed Gallery export keeps the item in the Vault', () async {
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
      statusExportService: _RecordingStatusExportService(succeeds: false),
    );

    final result = await helper.moveOutToGallery(item);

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

class _RecordingStatusExportService extends StatusExportService {
  final bool succeeds;
  final List<String> savedPaths = [];

  _RecordingStatusExportService({this.succeeds = true});

  @override
  Future<StatusExportResult> saveStatus(StatusItem item) async {
    savedPaths.add(item.path);
    return StatusExportResult(
      ok: succeeds,
      message: succeeds ? 'Saved to Gallery' : 'Gallery save failed',
    );
  }
}
