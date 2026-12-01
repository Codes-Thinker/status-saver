import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/media_switcher.dart';
import 'package:watsapp_status_sever/widgets/saved_media_tile.dart';
import '../models/status_item.dart';
import '../providers/status_provider.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _selectedTypeIndex = 0; // 0 = Photos, 1 = Videos

  void _showSnack(String message) {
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
    final mediaType = _selectedTypeIndex == 0
        ? MediaType.photo
        : MediaType.video;
    final items = statusProvider.getSavedByType(mediaType);
    final emptyLabel = mediaType == MediaType.photo ? 'photos' : 'videos';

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
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                    size: r.dp(22),
                  ),
                ),
                SizedBox(width: r.dp(6)),
                Text(
                  'Saved Media',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ), 
            SizedBox(height: r.dp(4)),
            Text(
              'Share, favorite or move to vault with one tap',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(12.5),
              ),
            ),
            SizedBox(height: r.dp(14)),

            MediaTypeSwitcher(
              selectedIndex: _selectedTypeIndex,
              onChanged: (index) => setState(() => _selectedTypeIndex = index),
            ),
            SizedBox(height: r.dp(14)),

            Expanded(
              child: items.isEmpty
                  ? EmptyStateView(
                      icon: Icons.bookmark_border_rounded,
                      title: 'No saved $emptyLabel yet',
                      subtitle:
                          'Statuses you save from WhatsApp will appear here',
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => Divider(
                        color: AppColors.border.withValues(alpha: 0.45),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return SavedMediaTile(
                          item: item,
                          onTap: () => _showSnack('Preview: ${item.fileName}'),
                          onShare: () =>
                              _showSnack('Sharing ${item.fileName}...'),
                          onFavorite: () {
                            statusProvider.toggleFavorite(item.id);
                            _showSnack(
                              item.isFavorite
                                  ? 'Added to Favorites'
                                  : 'Removed from Favorites',
                            );
                          },
                          onMoveToVault: () {
                            statusProvider.moveToVault(item.id);
                            _showSnack('Moved to Private Vault');
                          },
                          onDelete: () {
                            statusProvider.deleteSaved(item.id);
                            _showSnack('Deleted ${item.fileName}');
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
