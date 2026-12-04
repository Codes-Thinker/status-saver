import 'dart:io';

import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

enum VaultMediaAction { moveOut, delete }

class PrivacyVaultMediaTile extends StatelessWidget {
  final VaultMediaItem item;
  final VoidCallback onTap;
  final ValueChanged<VaultMediaAction> onAction;
  final bool actionsEnabled;

  const PrivacyVaultMediaTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onAction,
    this.actionsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final thumbnailSize = r.dp(58);

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: r.dp(4),
        vertical: r.dp(4),
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(r.dp(12)),
        child: SizedBox(
          width: thumbnailSize,
          height: thumbnailSize,
          child: item.type == VaultMediaType.video
              ? ColoredBox(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.videocam_rounded,
                    color: AppColors.primary,
                    size: r.dp(27),
                  ),
                )
              : Image.file(
                  File(item.filePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: AppColors.surfaceLight,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textSecondary,
                      size: r.dp(24),
                    ),
                  ),
                ),
        ),
      ),
      title: Text(
        item.fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: r.sp(14),
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: EdgeInsets.only(top: r.dp(4)),
        child: Text(
          '${_dateLabel(item)} • ${_formatSize(item.sizeBytes)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: r.sp(11.5),
          ),
        ),
      ),
      onTap: onTap,
      trailing: PopupMenuButton<VaultMediaAction>(
        enabled: actionsEnabled,
        tooltip: 'Vault item actions',
        icon: const Icon(Icons.more_vert_rounded),
        onSelected: onAction,
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: VaultMediaAction.moveOut,
            child: Text('Move Out'),
          ),
          PopupMenuItem(
            value: VaultMediaAction.delete,
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _dateLabel(VaultMediaItem item) {
    if (item.statusDate != null && item.statusDate!.isNotEmpty) {
      return item.statusDate!;
    }
    final date = item.addedAt.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
