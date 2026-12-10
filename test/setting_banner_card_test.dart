import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/widgets/setting_banner_card.dart';

void main() {
  testWidgets('uses the promo image and keeps its copy visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PromoBannerCard(
            tag: 'PRO UNLOCK',
            title: 'Remove Ads',
            subtitle: 'Enjoy Status Saver without any ads',
            icon: Icons.star,
            gradientColors: [Colors.teal],
            backgroundImageAsset: 'assets/featurecrad/proo.jpeg',
          ),
        ),
      ),
    );

    expect(find.text('PRO UNLOCK'), findsOneWidget);
    expect(find.text('Remove Ads'), findsOneWidget);
    expect(find.text('Enjoy Status Saver without any ads'), findsOneWidget);

    final promoCard = tester.widget<Container>(
      find.descendant(
        of: find.byType(PromoBannerCard),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).image != null,
        ),
      ),
    );
    final image = (promoCard.decoration as BoxDecoration).image;

    expect(image?.image, isA<AssetImage>());
    expect(
      (image!.image as AssetImage).assetName,
      'assets/featurecrad/proo.jpeg',
    );
  });
}
