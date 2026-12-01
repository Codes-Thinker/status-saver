import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/saved_media_tile.dart';
import '../providers/status_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final statusProvider = context.watch<StatusProvider>();
    final favorites = statusProvider.favoriteStatuses;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          r.horizontalPadding,
          r.dp(14),
          r.horizontalPadding,
          r.dp(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Favorites',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(24),
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                if (favorites.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.dp(10),
                      vertical: r.dp(4),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.favPink.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(r.dp(20)),
                    ),
                    child: Text(
                      '${favorites.length}',
                      style: TextStyle(
                        color: AppColors.favPink,
                        fontSize: r.sp(12.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: r.dp(4)),
            Text(
              'Quick access to your starred photos & videos',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(12.5),
              ),
            ),
            SizedBox(height: r.dp(14)),

            Expanded(
              child: favorites.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.favorite_border_rounded,
                      iconColor: AppColors.favPink,
                      title: 'No favorites yet',
                      subtitle:
                          'Tap "Add to Favorites" from Saved Media to pin items here',
                    )
                  : ListView.separated(
                      itemCount: favorites.length,
                      separatorBuilder: (_, __) => Divider(
                        color: AppColors.border.withValues(alpha: 0.45),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final item = favorites[index];
                        return SavedMediaTile(
                          item: item,
                          onTap: () =>
                              _showSnack(context, 'Preview: ${item.fileName}'),
                          onShare: () => _showSnack(
                            context,
                            'Sharing ${item.fileName}...',
                          ),
                          onFavorite: () {
                            statusProvider.toggleFavorite(item.id);
                            _showSnack(context, 'Removed from Favorites');
                          },
                          onMoveToVault: () {
                            statusProvider.moveToVault(item.id);
                            _showSnack(context, 'Moved to Private Vault');
                          },
                          onDelete: () {
                            statusProvider.deleteSaved(item.id);
                            _showSnack(context, 'Deleted ${item.fileName}');
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
