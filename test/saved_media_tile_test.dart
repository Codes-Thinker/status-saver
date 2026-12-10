import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/widgets/saved_media_tile.dart';

void main() {
  testWidgets('favorite menu keeps share, remove favorite, and vault actions', (
    tester,
  ) async {
    var shareCount = 0;
    var favoriteCount = 0;
    var vaultCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SavedMediaTile(
            item: _item(isFavorite: true),
            onTap: () {},
            onShare: () => shareCount++,
            onFavorite: () => favoriteCount++,
            onMoveToVault: () => vaultCount++,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();

    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Remove Favorite'), findsOneWidget);
    expect(find.text('Move to Private Vault'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(shareCount, 1);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove Favorite'));
    await tester.pumpAndSettle();
    expect(favoriteCount, 1);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to Private Vault'));
    await tester.pumpAndSettle();
    expect(vaultCount, 1);
  });

  testWidgets('saved media menu retains delete and add-to-favorites actions', (
    tester,
  ) async {
    var deleteCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SavedMediaTile(
            item: _item(),
            onTap: () {},
            onShare: () {},
            onFavorite: () {},
            onMoveToVault: () {},
            onDelete: () => deleteCount++,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();

    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Add to Favorites'), findsOneWidget);
    expect(find.text('Move to Private Vault'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleteCount, 1);
  });
}

StatusItem _item({bool isFavorite = false}) {
  return StatusItem(
    id: 'status-1',
    fileName: 'status.jpg',
    path: '/missing/status.jpg',
    type: MediaType.photo,
    source: StatusSource.whatsapp,
    date: 'Today',
    size: '1 KB',
    isSaved: true,
    isFavorite: isFavorite,
  );
}
