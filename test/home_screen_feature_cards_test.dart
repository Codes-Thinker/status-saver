import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/navigation_provider.dart';
import 'package:watsapp_status_sever/screens/home_screen.dart';

void main() {
  testWidgets('feature cards use matching images behind their labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navigationProvider = NavigationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: navigationProvider,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    final featureImagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => image.image)
        .whereType<AssetImage>()
        .map((image) => image.assetName)
        .toSet();

    expect(
      featureImagePaths,
      containsAll([
        'assets/featurecrad/image.png_1b535fd0.jpg',
        'assets/featurecrad/image.png_b701b42a.jpg',
        'assets/featurecrad/pvv.webp',
        'assets/featurecrad/stt.webp',
        'assets/featurecrad/image.png_4fb00592.jpg',
      ]),
    );
    expect(find.text('WhatsApp Status'), findsOneWidget);
    expect(find.text('WhatsApp Business'), findsOneWidget);
    expect(find.text('Private Vault'), findsOneWidget);
    expect(find.text('Text Status Maker'), findsOneWidget);
    final favoritesCard = find.text('Favorites');
    expect(favoritesCard, findsOneWidget);
    await tester.tap(favoritesCard);
    expect(navigationProvider.currentIndex, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    navigationProvider.dispose();
  });
}
