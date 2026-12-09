import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/models/banner_data.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/navigation_provider.dart';
import 'package:watsapp_status_sever/screens/status_browser_screen.dart';
import 'package:watsapp_status_sever/screens/status_text_maker.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_screen.dart';

class HomeTopCard extends StatefulWidget {
  final Duration autoScrollInterval;

  const HomeTopCard({
    super.key,
    this.autoScrollInterval = const Duration(seconds: 3),
  });

  @override
  State<HomeTopCard> createState() => _HomeTopCardState();
}

class _HomeTopCardState extends State<HomeTopCard> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _activeIndex = 0;
  late final List<AutoBannerItem> _cards = [
    AutoBannerItem(
      tag: 'WHATSAPP BUSINESS',
      title: 'WhatsApp Business\nStatus Saver',
      subtitle: 'View and save business statuses',
      imagePath: 'assets/watsppbussine.webp',
      onTap: (context, _) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              const StatusBrowserScreen(source: StatusSource.whatsappBusiness),
        ),
      ),
    ),
    AutoBannerItem(
      tag: 'WHATSAPP STATUS',
      title: 'Save WhatsApp\nStatuses',
      subtitle: 'View and save photos and videos',
      imagePath: 'assets/watspp.webp',
      onTap: (context, _) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              const StatusBrowserScreen(source: StatusSource.whatsapp),
        ),
      ),
    ),
    AutoBannerItem(
      tag: 'TEXT STATUS MAKER',
      title: 'Create a Text\nStatus',
      subtitle: 'Choose a design and share it',
      imagePath: 'assets/textmaker.webp',
      onTap: (context, _) => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const TextStatusMakerScreen())),
    ),
    AutoBannerItem(
      tag: 'PRIVATE VAULT',
      title: 'Private & Secure\nVault',
      subtitle: 'Keep saved media protected',
      imagePath: 'assets/privatevault.webp',
      onTap: (context, _) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PrivacyVaultScreen()));
      },
    ),
    AutoBannerItem(
      tag: 'SAVED MEDIA',
      title: 'Saved Media\nLibrary',
      subtitle: 'View and share saved photos and videos',
      imagePath: 'assets/savedmedia.webp',
      onTap: (_, navProvider) => navProvider.setIndex(1),
    ),
    AutoBannerItem(
      tag: 'FAVORITES',
      title: 'Your Favorite\nStatuses',
      subtitle: 'Open your favorited saved media',
      imagePath: 'assets/favourite.webp',
      onTap: (_, navProvider) => navProvider.setIndex(2),
    ),
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.autoScrollInterval, (_) {
      if (!mounted || !_controller.hasClients || _cards.isEmpty) return;
      final nextIndex = (_activeIndex + 1) % _cards.length;
      _controller.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _activeIndex = index);
    _startAutoScroll();
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Column(
      children: [
        SizedBox(
          height: r.bannerHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _timer?.cancel();
              } else if (notification is ScrollEndNotification) {
                _startAutoScroll();
              }
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: _cards.length,
              onPageChanged: (idx) => setState(() => _activeIndex = idx),
              itemBuilder: (context, index) {
                final card = _cards[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.dp(2)),
                  child: _HomePromoCard(
                    card: card,
                    onTap: () =>
                        card.onTap(context, context.read<NavigationProvider>()),
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: r.dp(10)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_cards.length, (index) {
            final isActive = _activeIndex == index;
            return GestureDetector(
              onTap: () => _goToPage(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? r.dp(18) : r.dp(6),
                height: r.dp(6),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HomePromoCard extends StatelessWidget {
  final AutoBannerItem card;
  final VoidCallback onTap;

  const _HomePromoCard({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final borderRadius = BorderRadius.circular(r.dp(18));

    return ClipRRect(
      borderRadius: borderRadius,
      child: Material(
        color: AppColors.surfaceCard,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(card.imagePath, fit: BoxFit.cover),
              Padding(
                padding: EdgeInsets.all(r.dp(16)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: r.width * 0.68,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: r.sp(9.5),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: r.dp(6)),
                        Text(
                          card.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: r.sp(16),
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: r.dp(3)),
                        Text(
                          card.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: r.sp(11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
