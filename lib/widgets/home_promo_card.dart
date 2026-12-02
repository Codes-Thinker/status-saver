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
import 'package:watsapp_status_sever/widgets/setting_banner_card.dart';

class HomeTopCard extends StatefulWidget {
  final VoidCallback? onVaultTap;
  final VoidCallback? onMakerTap;
  final Duration autoScrollInterval;

  const HomeTopCard({
    super.key,
    this.onVaultTap,
    this.onMakerTap,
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
    // 1. WhatsApp Business (Teal -> Mint)
    AutoBannerItem(
      tag: 'WHATSAPP BUSINESS',
      title: 'Works with\nWhatsApp Business',
      subtitle: 'Both Personal & Business • Fast Save',
      icon: Icons.business_center_rounded,
      gradientColors: const [Color(0xFF14B8A6), Color(0xFF2DD4BF)],
      onTap: (context, _) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              const StatusBrowserScreen(source: StatusSource.whatsappBusiness),
        ),
      ),
    ),
    // 2. Edit & Share (Amber -> Coral Orange)
    AutoBannerItem(
      tag: 'EDIT & SHARE',
      title: 'Edit & Share\nStatus Media',
      subtitle: 'Add Text • Crop • Enhance Photos',
      icon: Icons.edit_note_rounded,
      gradientColors: const [Color(0xFFF59E0B), Color(0xFFFB923C)],
      onTap: (context, _) {
        widget.onMakerTap?.call();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                const TextStatusMakerScreen(), // apni maker screen ka naam
          ),
        );
      },
    ),
    // 3. Private & Secure Vault (Indigo -> Soft Violet)
    AutoBannerItem(
      tag: 'PRIVATE & SECURE',
      title: 'Private &\nSecure Vault',
      subtitle: 'Lock Your Vault • PIN Protected',
      icon: Icons.lock_person_rounded,
      gradientColors: const [Color(0xFF6366F1), Color(0xFFA78BFA)],
      onTap: (context, _) {
        widget.onVaultTap?.call();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PrivacyVaultScreen()));
      },
    ),
    // 4. Organize Downloads (Sky Blue -> Cyan)
    AutoBannerItem(
      tag: 'ORGANIZED LIBRARY',
      title: 'Organize Your\nDownloads',
      subtitle: 'Favorites • History • Easy Access',
      icon: Icons.folder_special_rounded,
      gradientColors: const [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
      onTap: (_, navProvider) => navProvider.setIndex(1),
    ),
    // 5. Keep Best Moments (Rose -> Soft Pink)
    AutoBannerItem(
      tag: 'KEEP BEST MOMENTS',
      title: 'Keep Your Best\nMoments Forever',
      subtitle: 'Save • Enjoy • Watch Anytime',
      icon: Icons.photo_library_rounded,
      gradientColors: const [Color(0xFFF43F5E), Color(0xFFFB7185)],
      onTap: (_, navProvider) => navProvider.setIndex(2),
    ),
    // 6. Save Anything (Emerald -> Teal)
    AutoBannerItem(
      tag: 'SAVE ANYTHING',
      title: 'Save Anything\nInstantly',
      subtitle: 'Photos • Videos • Status Clips',
      icon: Icons.download_for_offline_rounded,
      gradientColors: const [Color(0xFF10B981), Color(0xFF34D399)],
      onTap: (context, _) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              const StatusBrowserScreen(source: StatusSource.whatsapp),
        ),
      ),
    ),
  ];
  void _defaultSnack(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceCard,
        content: Text(
          '$label coming up next!',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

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
          height: r.bannerHeight > 80 ? r.bannerHeight : r.dp(150),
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
                  child: PromoBannerCard(
                    tag: card.tag,
                    title: card.title,
                    subtitle: card.subtitle,
                    icon: card.icon,
                    gradientColors: card.gradientColors,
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
