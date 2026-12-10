import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/navigation_provider.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/home_screen.dart';
import 'package:watsapp_status_sever/screens/navigation_bar.dart';
import 'package:watsapp_status_sever/utils/app_theme.dart';

void main() {
  testWidgets('switches tabs and returns to Home on system back', (
    tester,
  ) async {
    final navigationProvider = NavigationProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: navigationProvider),
          ChangeNotifierProvider(create: (_) => StatusProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(navigationProvider.currentIndex, 0);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.byType(GButton).at(1));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(navigationProvider.currentIndex, 1);
    expect(find.text('Saved'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(navigationProvider.currentIndex, 0);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Favorites feature card selects the Favorites nav tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navigationProvider = NavigationProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: navigationProvider),
          ChangeNotifierProvider(create: (_) => StatusProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeScreen = find.byType(HomeScreen);
    final favoritesCard = find.descendant(
      of: homeScreen,
      matching: find.text('Favorites'),
    );
    await tester.tap(favoritesCard);
    await tester.pumpAndSettle();

    expect(navigationProvider.currentIndex, 2);
    expect(tester.widget<GNav>(find.byType(GNav)).selectedIndex, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    navigationProvider.dispose();
  });
}
