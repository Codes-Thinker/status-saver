import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/sotage_cleanup.dart';

Future<void> showStorageCleanupSheet(
  BuildContext context, {
  required AppStorageService storageService,
  required Future<void> Function() onSavedMediaCleared,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StorageCleanupSheet(
      storageService: storageService,
      onSavedMediaCleared: onSavedMediaCleared,
    ),
  );
}

class StorageCleanupSheet extends StatefulWidget {
  final AppStorageService storageService;
  final Future<void> Function() onSavedMediaCleared;

  const StorageCleanupSheet({
    super.key,
    required this.storageService,
    required this.onSavedMediaCleared,
  });

  @override
  State<StorageCleanupSheet> createState() => _StorageCleanupSheetState();
}

class _StorageCleanupSheetState extends State<StorageCleanupSheet> {
  StorageUsage? _usage;
  String? _loadError;
  bool _isLoading = true;
  bool _isClearing = false;

  @override
  void initState() {
    super.initState();
    _refreshUsage();
  }

  Future<void> _refreshUsage() async {
    try {
      final usage = await widget.storageService.getStorageUsage();
      if (!mounted) return;
      setState(() {
        _usage = usage;
        _loadError = null;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not read app storage usage: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not read storage usage.';
        _isLoading = false;
      });
    }
  }

  Future<bool> _confirmClear({
    required String title,
    required String message,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.scaffoldBg,
        title: Text(
          title,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Clear',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _clearCache() async {
    final confirmed = await _confirmClear(
      title: 'Clear Cache?',
      message: 'Temporary previews and cache will be removed.',
    );
    if (!confirmed) return;
    await _clearStorage(savedMedia: false);
  }

  Future<void> _clearSavedMedia() async {
    final confirmed = await _confirmClear(
      title: 'Clear Saved Media?',
      message:
          'App-saved media will be removed. Files in Gallery and Private Vault will not be deleted.',
    );
    if (!confirmed) return;
    await _clearStorage(savedMedia: true);
  }

  Future<void> _clearStorage({required bool savedMedia}) async {
    if (_isClearing) return;
    setState(() => _isClearing = true);

    try {
      if (savedMedia) {
        await widget.onSavedMediaCleared();
      } else {
        await widget.storageService.clearCache();
      }
    } catch (error, stackTrace) {
      debugPrint('Could not clear app storage: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _isClearing = false);
      _showSnack(
        savedMedia ? 'Could not clear Saved Media.' : 'Could not clear cache.',
      );
      return;
    }

    try {
      final usage = await widget.storageService.getStorageUsage();
      if (!mounted) return;
      setState(() {
        _usage = usage;
        _loadError = null;
        _isClearing = false;
      });
      _showSnack(savedMedia ? 'Saved Media cleared.' : 'Cache cleared.');
    } catch (error, stackTrace) {
      debugPrint('Could not refresh app storage usage: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _isClearing = false);
      _showSnack('Storage cleared, but its usage could not be refreshed.');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: kSnackBarDuration),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final usage = _usage ?? StorageUsage.empty;
    final totalBytes = usage.totalBytes;
    final savedPercent = totalBytes == 0
        ? 0
        : (usage.savedMediaBytes / totalBytes * 100).round();
    final cachePercent = 100 - savedPercent;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(r.dp(24))),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            r.horizontalPadding,
            r.dp(10),
            r.horizontalPadding,
            r.dp(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: r.dp(36),
                height: r.dp(4),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(height: r.dp(10)),
              Row(
                children: [
                  Icon(
                    Icons.cleaning_services_rounded,
                    color: const Color(0xFF10B981),
                    size: r.dp(20),
                  ),
                  SizedBox(width: r.dp(8)),
                  Expanded(
                    child: Text(
                      'Storage Cleanup',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: r.sp(18),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.dp(8)),
              StorageCircularGauge(
                usedText: _isLoading
                    ? '...'
                    : AppStorageService.formatBytes(totalBytes),
                quotaText: 'Cache + Saved Media',
                badgeText: '$savedPercent% Saved • $cachePercent% Cache',
                progress: totalBytes == 0
                    ? 0
                    : usage.savedMediaBytes / totalBytes,
              ),
              if (_loadError != null) ...[
                SizedBox(height: r.dp(8)),
                Text(
                  _loadError!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ],
              SizedBox(height: r.dp(16)),
              StorageItemActionCard(
                icon: CupertinoIcons.trash,
                title: 'Cache',
                subtitle:
                    'Temporary previews and cached files • ${AppStorageService.formatBytes(usage.cacheBytes)}',
                buttonText: _isClearing ? 'Please wait' : 'Clear Cache',
                enabled:
                    !_isClearing && (_usage == null || usage.cacheBytes > 0),
                onTap: _clearCache,
              ),
              SizedBox(height: r.dp(10)),
              StorageItemActionCard(
                icon: CupertinoIcons.photo,
                title: 'Saved Media',
                subtitle:
                    'Files stored by the app • ${AppStorageService.formatBytes(usage.savedMediaBytes)}',
                buttonText: _isClearing ? 'Please wait' : 'Clear Media',
                enabled: !_isClearing,
                onTap: _clearSavedMedia,
              ),
              SizedBox(height: r.dp(14)),
              StorageActionButton(
                label: 'Cancel',
                backgroundColor: AppColors.surfaceCard,
                foregroundColor: AppColors.textPrimary,
                borderColor: AppColors.border,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
