import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/favourite_screen.dart';
import 'package:watsapp_status_sever/screens/saved_screen.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';

void main() {
  testWidgets('vault item opens in a read-only status viewer', (tester) async {
    final vaultItem = VaultMediaItem(
      id: 'vault-1',
      fileName: 'private.jpg',
      filePath: '',
      type: VaultMediaType.image,
      addedAt: DateTime(2026),
      sizeBytes: 120,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => openStatusViewer(
                context,
                item: vaultItemToStatusItem(vaultItem),
                titleOverride: 'Private Vault',
                showActions: false,
              ),
              child: const Text('Open vault item'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open vault item'));
    await tester.pumpAndSettle();

    expect(find.text('Private Vault'), findsOneWidget);
    expect(find.text('private.jpg'), findsOneWidget);
    expect(find.text('This photo is unavailable.'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(find.text('Share'), findsNothing);
    expect(find.text('Favorite'), findsNothing);
  });

  testWidgets('saved media item opens in the status viewer', (tester) async {
    final provider = _providerWithItem(isSaved: true);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: SavedScreen())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('status.jpg'));
    await tester.pumpAndSettle();

    expect(find.text('WhatsApp Status'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
  });

  testWidgets('favorite item opens in the status viewer', (tester) async {
    final provider = _providerWithItem(isFavorite: true);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: FavoritesScreen())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('status.jpg'));
    await tester.pumpAndSettle();

    expect(find.text('WhatsApp Status'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
  });
}

StatusProvider _providerWithItem({
  bool isSaved = false,
  bool isFavorite = false,
}) {
  final provider = StatusProvider();
  provider.setSourceItems(StatusSource.whatsapp, [
    StatusItem(
      id: 'status-1',
      fileName: 'status.jpg',
      path: '',
      type: MediaType.photo,
      source: StatusSource.whatsapp,
      date: 'Today',
      size: '1 KB',
      isSaved: isSaved,
      isFavorite: isFavorite,
    ),
  ]);
  return provider;
}
