import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/screens/favourite_screen.dart';
import 'package:watsapp_status_sever/screens/more_screeen.dart';
import 'package:watsapp_status_sever/screens/saved_screen.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/utils/double_back_exit_helper.dart';
import '../providers/navigation_provider.dart';
import 'home_screen.dart';

const int _homeTabIndex = 0;
const Duration _exitTimeWindow = Duration(seconds: 2);
const String _exitMessage = 'Press back again to exit';
const Duration _navigationAnimationDuration = Duration(milliseconds: 250);
const double _navigationIconSize = 22;
const double _navigationTabRadius = 24;
const double _navigationHorizontalPadding = 14;
const double _navigationVerticalPadding = 11;
const double _navigationIconLabelGap = 8;

const List<GButton> _navigationTabs = [
  GButton(icon: Icons.home_outlined, text: 'Home'),
  GButton(icon: Icons.bookmark_border_rounded, text: 'Saved'),
  GButton(icon: Icons.favorite_border_rounded, text: 'Favorites'),
  GButton(icon: Icons.settings_outlined, text: 'Settings'),
];

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  DateTime? _lastBackPressTime;

  void _handleBackPress(NavigationProvider navProvider) {
    if (!mounted) return;

    if (navProvider.currentIndex != _homeTabIndex) {
      _lastBackPressTime = null;
      navProvider.setIndex(_homeTabIndex);
      return;
    }

    final now = DateTime.now();
    if (isSecondBackPressWithinWindow(
      lastBackPress: _lastBackPressTime,
      currentPress: now,
      exitTimeWindow: _exitTimeWindow,
    )) {
      _lastBackPressTime = null;
      SystemNavigator.pop();
      return;
    }

    _lastBackPressTime = now;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(_exitMessage),
          duration: kSnackBarDuration,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = context.watch<NavigationProvider>();
    final r = Responsive(context);

    final screens = [
      const HomeScreen(),
      const SavedScreen(),
      const FavoritesScreen(),
      const MoreScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackPress(navProvider);
      },
      child: Scaffold(
        body: IndexedStack(index: navProvider.currentIndex, children: screens),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.8),
            ),
            color: AppColors.scaffoldBg,
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.dp(_navigationHorizontalPadding),
                vertical: r.dp(8),
              ),
              child: GNav(
                tabs: _navigationTabs,
                selectedIndex: navProvider.currentIndex,
                onTabChange: navProvider.setIndex,
                gap: r.dp(_navigationIconLabelGap),
                padding: EdgeInsets.symmetric(
                  horizontal: r.dp(_navigationHorizontalPadding),
                  vertical: r.dp(_navigationVerticalPadding),
                ),
                iconSize: r.dp(_navigationIconSize),
                activeColor: AppColors.primary,
                color: AppColors.textSecondary,
                backgroundColor: AppColors.scaffoldBg,
                tabBackgroundColor: AppColors.surfaceLight,
                tabBorderRadius: r.dp(_navigationTabRadius),
                duration: _navigationAnimationDuration,
                textStyle: TextStyle(
                  fontSize: r.sp(12),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
