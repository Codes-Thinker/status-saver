import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/media_switcher.dart';
import 'package:watsapp_status_sever/widgets/saved_media_tile.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import '../models/status_item.dart';
import '../providers/status_provider.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final StatusExportService _statusExportService = StatusExportService();
  int _selectedTypeIndex = 0; // 0 = Photos, 1 = Videos

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: kSnackBarDuration),
    );
  }

  Future<void> _shareStatus(StatusItem item) async {
    final result = await _statusExportService.shareStatus(item);
    if (mounted) _showSnack(result.message);
  }

  Future<void> _saveToGallery(StatusItem item) async {
    final result = await _statusExportService.saveStatus(item);
    if (mounted) _showSnack(result.message);
  }

  Future<void> _moveToVault(StatusProvider provider, StatusItem item) async {
    try {
      await provider.moveToVault(item.id);
      if (mounted) _showSnack('Moved to Private Vault');
    } catch (error, stackTrace) {
      debugPrint('Could not move status to vault: $error\n$stackTrace');
      if (mounted) _showSnack('Could not move ${item.fileName} to the vault.');
    }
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
            SizedBox(width: r.dp(6)),
            Text(
              'Saved Media',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: r.sp(24),
                fontWeight: FontWeight.w800,
              ),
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
                      icon: CupertinoIcons.bookmark,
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
                          onTap: () => openStatusViewer(
                            context,
                            item: item,
                            statuses: items,
                            initialIndex: index,
                          ),
                          onShare: () => _shareStatus(item),
                          onSaveToGallery: () => _saveToGallery(item),
                          onFavorite: () async {
                            try {
                              final isFavorite = await statusProvider
                                  .toggleFavorite(item.id);
                              if (mounted) {
                                _showSnack(
                                  isFavorite
                                      ? 'Added to Favorites'
                                      : 'Removed from Favorites',
                                );
                              }
                            } catch (error, stackTrace) {
                              debugPrint(
                                'Could not update favorite status: '
                                '$error\n$stackTrace',
                              );
                              if (mounted) {
                                _showSnack('Could not update favorites.');
                              }
                            }
                          },
                          onMoveToVault: () =>
                              _moveToVault(statusProvider, item),
                          onDelete: () async {
                            try {
                              await statusProvider.deleteSaved(item.id);
                              if (mounted) {
                                _showSnack('Deleted');
                              }
                            } catch (error, stackTrace) {
                              debugPrint(
                                'Could not delete saved status: '
                                '$error\n$stackTrace',
                              );
                              if (mounted) {
                                _showSnack(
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
