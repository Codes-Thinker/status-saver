import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_media_tile.dart';

void main() {
  testWidgets('shows a menu with Move Out and Delete actions', (tester) async {
    final actions = <VaultMediaAction>[];
    final item = VaultMediaItem(
      id: 'vault-1',
      fileName: 'video.mp4',
      filePath: 'video.mp4',
      type: VaultMediaType.video,
      addedAt: DateTime(2026, 12, 3),
      sizeBytes: 1200,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrivacyVaultMediaTile(
            item: item,
            onTap: () {},
            onAction: actions.add,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Move Out'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    await tester.tap(find.text('Move Out'));
    await tester.pumpAndSettle();
    expect(actions, [VaultMediaAction.moveOut]);
  });
}
