import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_thumb.dart';

class SavedMediaTile extends StatelessWidget {
  final StatusItem item;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onSaveToGallery;
  final VoidCallback onFavorite;
  final VoidCallback onMoveToVault;
  final VoidCallback? onDelete;

  const SavedMediaTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onShare,
    required this.onSaveToGallery,
    required this.onFavorite,
    required this.onMoveToVault,
    this.onDelete,
  });

  void _showActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.scaffoldBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => _SavedMediaActionsSheet(
        item: item,
        onShare: onShare,
        onSaveToGallery: onSaveToGallery,
        onFavorite: onFavorite,
        onMoveToVault: onMoveToVault,
        onDelete: onDelete,
      ),
    );
  }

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
            IconButton(
              tooltip: 'More actions',
              onPressed: () => _showActions(context),
              icon: Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
                size: r.dp(22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedMediaActionsSheet extends StatelessWidget {
  final StatusItem item;
  final VoidCallback onShare;
  final VoidCallback onSaveToGallery;
  final VoidCallback onFavorite;
  final VoidCallback onMoveToVault;
  final VoidCallback? onDelete;

  const _SavedMediaActionsSheet({
    required this.item,
    required this.onShare,
    required this.onSaveToGallery,
    required this.onFavorite,
    required this.onMoveToVault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(r.dp(20), r.dp(10), r.dp(20), r.dp(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: r.dp(36),
                height: r.dp(5),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(r.dp(5)),
                ),
              ),
              SizedBox(height: r.dp(14)),
              _buildMediaHeader(r),
              SizedBox(height: r.dp(12)),
              Divider(color: AppColors.border, height: 1),
              _buildAction(
                context,
                r,
                icon: Icons.ios_share_rounded,
                label: 'Share',
                onTap: onShare,
              ),
              _buildAction(
                context,
                r,
                icon: Icons.file_download_outlined,
                label: 'Save to Gallery',
                onTap: onSaveToGallery,
              ),
              _buildAction(
                context,
                r,
                icon: item.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: item.isFavorite ? 'Remove Favorite' : 'Add to Favorites',
                onTap: onFavorite,
              ),
              _buildAction(
                context,
                r,
                icon: Icons.shield_outlined,
                label: 'Move to Private Vault',
                onTap: onMoveToVault,
              ),
              if (onDelete != null)
                _buildAction(
                  context,
                  r,
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  onTap: onDelete!,
                  isDestructive: true,
                  isLast: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaHeader(Responsive r) {
    final thumbSize = r.dp(58);

    return Container(
      padding: EdgeInsets.all(r.dp(10)),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(r.dp(16)),
      ),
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
                        size: r.dp(24),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: r.dp(12)),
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
                    fontSize: r.sp(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.dp(5)),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: r.dp(8),
                  runSpacing: r.dp(4),
                  children: [
                    Text(
                      '${item.date} • ${item.size}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: r.sp(12),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.dp(9),
                        vertical: r.dp(4),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(r.dp(20)),
                      ),
                      child: Text(
                        item.type == MediaType.photo
                            ? 'Photo Status'
                            : 'Video Status',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: r.sp(11),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(
    BuildContext context,
    Responsive r, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(r.dp(12)),
          onTap: () {
            Navigator.of(context).pop();
            onTap();
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: r.dp(10)),
            child: Row(
              children: [
                Container(
                  width: r.dp(36),
                  height: r.dp(36),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: r.dp(21)),
                ),
                SizedBox(width: r.dp(14)),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isDestructive
                          ? AppColors.danger
                          : AppColors.textPrimary,
                      fontSize: r.sp(15.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            color: AppColors.border.withValues(alpha: 0.75),
            height: 1,
            indent: r.dp(44),
          ),
      ],
    );
  }
}
