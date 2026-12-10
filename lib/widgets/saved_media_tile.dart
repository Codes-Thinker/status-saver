import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_thumb.dart';

class SavedMediaTile extends StatelessWidget {
  final StatusItem item;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onFavorite;
  final VoidCallback onMoveToVault;
  final VoidCallback? onDelete;

  const SavedMediaTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onShare,
    required this.onFavorite,
    required this.onMoveToVault,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final thumbSize = r.dp(56);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(r.dp(14)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: r.dp(8), horizontal: r.dp(4)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(r.dp(12)),
              child: SizedBox(
                width: thumbSize,
                height: thumbSize,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    StatusThumb(item: item),
                    if (item.type == MediaType.video)
                      ColoredBox(
                        color: Colors.black38,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: r.dp(22),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: r.dp(13)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: r.sp(14),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: r.dp(4)),
                  Text(
                    '${item.date} • ${item.size}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: r.sp(11.5),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              color: AppColors.surfaceLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(r.dp(14)),
                side: const BorderSide(color: AppColors.border),
              ),
              icon: Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
                size: r.dp(22),
              ),
              onSelected: (value) {
                if (value == 'share') onShare();
                if (value == 'fav') onFavorite();
                if (value == 'vault') onMoveToVault();
                if (value == 'delete') onDelete?.call();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'share',
                  child: Text('Share', style: TextStyle(fontSize: r.sp(13.5))),
                ),
                PopupMenuItem(
                  value: 'fav',
                  child: Text(
                    item.isFavorite ? 'Remove Favorite' : 'Add to Favorites',
                    style: TextStyle(fontSize: r.sp(13.5)),
                  ),
                ),
                PopupMenuItem(
                  value: 'vault',
                  child: Text(
                    'Move to Private Vault',
                    style: TextStyle(fontSize: r.sp(13.5)),
                  ),
                ),
                if (onDelete != null)
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: r.sp(13.5),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
