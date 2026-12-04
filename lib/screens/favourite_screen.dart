import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/saved_media_tile.dart';
import '../providers/status_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(message, style: const TextStyle(color: Colors.black)),
        duration: kSnackBarDuration,
      ),
    );
  }

  Future<void> _moveToVault(
    BuildContext context,
    StatusProvider provider,
    StatusItem item,
  ) async {
    try {
      await provider.moveToVault(item.id);
      if (context.mounted) _showSnack(context, 'Moved to Private Vault');
    } catch (error, stackTrace) {
      debugPrint('Could not move status to vault: $error\n$stackTrace');
      if (context.mounted) {
        _showSnack(context, 'Could not move ${item.fileName} to the vault.');
      }
    }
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
                      itemBuilder: (itemContext, index) {
                        final item = favorites[index];
                        return SavedMediaTile(
                          item: item,
                          onTap: () => openStatusViewer(
                            itemContext,
                            item: item,
                            statuses: favorites,
                            initialIndex: index,
                          ),
                          onShare: () => _showSnack(
                            itemContext,
                            'Sharing ${item.fileName}...',
                          ),
                          onFavorite: () async {
                            try {
                              await statusProvider.toggleFavorite(item.id);
                              if (context.mounted) {
                                _showSnack(context, 'Removed from Favorites');
                              }
                            } catch (error, stackTrace) {
                              debugPrint(
                                'Could not remove favorite: '
                                '$error\n$stackTrace',
                              );
                              if (context.mounted) {
                                _showSnack(
                                  context,
                                  'Could not update favorites.',
                                );
                              }
                            }
                          },
                          onMoveToVault: () =>
                              _moveToVault(context, statusProvider, item),
                          onDelete: () async {
                            try {
                              await statusProvider.deleteSaved(item.id);
                              if (context.mounted) {
                                _showSnack(context, 'Deleted ${item.fileName}');
                              }
                            } catch (error, stackTrace) {
                              debugPrint(
                                'Could not delete favorite: '
                                '$error\n$stackTrace',
                              );
                              if (context.mounted) {
                                _showSnack(
                                  context,
                                  'Could not delete ${item.fileName}.',
                                );
                              }
                            }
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
