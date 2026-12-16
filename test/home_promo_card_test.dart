import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/navigation_provider.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/widgets/home_promo_card.dart';

void main() {
  testWidgets('home promos use their matching images', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HomeTopCard(autoScrollInterval: Duration(hours: 1)),
        ),
      ),
    );
    await tester.pump();

    const imagePaths = [
      'assets/wb.webp',
      'assets/w1.webp',
      'assets/ts.webp',
      'assets/ls.webp',
      'assets/save.webp',
      'assets/fv.webp',
    ];
    expect(_visibleAssetPaths(tester), contains(imagePaths.first));
    final titleFinder = find.text('WhatsApp Business\nStatus Saver');
    expect(titleFinder, findsOneWidget);
    expect(
      tester.widget<Text>(titleFinder).style?.color,
      AppColors.textPrimary,
    );

    final promoStack = tester
        .widgetList<Stack>(find.byType(Stack))
        .firstWhere((stack) => stack.children.any((child) => child is Image));
    expect(promoStack.children, hasLength(2));

    final pageDots = find.byType(AnimatedContainer);
    for (var index = 1; index < imagePaths.length; index++) {
      await tester.tap(pageDots.at(index));
      await tester.pumpAndSettle();
      expect(_visibleAssetPaths(tester), contains(imagePaths[index]));
    }

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('saved media and favorites promos open their matching tabs', (
    tester,
  ) async {
    final navigationProvider = NavigationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: navigationProvider,
        child: const MaterialApp(
          home: Scaffold(
            body: HomeTopCard(autoScrollInterval: Duration(hours: 1)),
          ),
        ),
      ),
    );
    await tester.pump();

    final pageDots = find.byType(AnimatedContainer);
    await tester.tap(pageDots.at(4));
    await tester.pumpAndSettle();
    final savedMediaTitle = find.text('Saved Media\nLibrary');
    expect(savedMediaTitle, findsOneWidget);
    await tester.tap(savedMediaTitle);
    expect(navigationProvider.currentIndex, 1);

    await tester.tap(pageDots.at(5));
    await tester.pumpAndSettle();
    final favoritesTitle = find.text('Your Favorite\nStatuses');
    expect(favoritesTitle, findsOneWidget);
    await tester.tap(favoritesTitle);
    expect(navigationProvider.currentIndex, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    navigationProvider.dispose();
  });

  testWidgets('text-maker promo opens the Text Status Maker screen', (
    tester,
  ) async {
    final navigationProvider = NavigationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: navigationProvider,
        child: const MaterialApp(
          home: Scaffold(
            body: HomeTopCard(autoScrollInterval: Duration(hours: 1)),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(AnimatedContainer).at(2));
    await tester.pumpAndSettle();
    final textMakerTitle = find.text('Create a Text\nStatus');
    expect(textMakerTitle, findsOneWidget);
    await tester.tap(textMakerTitle);
    await tester.pumpAndSettle();
    expect(find.text('Text Status Maker'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    navigationProvider.dispose();
  });
}

Set<String> _visibleAssetPaths(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => image.image)
      .whereType<AssetImage>()
      .map((image) => image.assetName)
      .toSet();
}
