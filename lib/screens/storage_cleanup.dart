import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/sotage_cleanup.dart';

Future<void> showStorageCleanupSheet(
  BuildContext context, {
  double cacheMb = 2.5,
  double savedMb = 14.2,
  double quotaMb = 50.0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StorageCleanupSheet(
      initialCacheMb: cacheMb,
      initialSavedMb: savedMb,
      quotaMb: quotaMb,
    ),
  );
}

class StorageCleanupSheet extends StatefulWidget {
  final double initialCacheMb;
  final double initialSavedMb;
  final double quotaMb;

  const StorageCleanupSheet({
    super.key,
    this.initialCacheMb = 2.5,
    this.initialSavedMb = 14.2,
    this.quotaMb = 50.0,
  });

  @override
  State<StorageCleanupSheet> createState() => _StorageCleanupSheetState();
}

class _StorageCleanupSheetState extends State<StorageCleanupSheet> {
  late double _cacheMb = widget.initialCacheMb;
  late double _savedMb = widget.initialSavedMb;

  double get _totalMb => _cacheMb + _savedMb;

  String _fmt(double mb) =>
      mb <= 0.001 ? '0 MB' : '${mb.toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final total = _totalMb;
    final savedPct = total > 0 ? ((_savedMb / total) * 100).round() : 0;
    final cachePct = total > 0 ? (100 - savedPct) : 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(r.dp(24))),
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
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
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.dp(8)),
              StorageCircularGauge(
                usedText: _fmt(total),
                quotaText: 'Used of ${widget.quotaMb.toStringAsFixed(0)} MB',
                badgeText: '$savedPct% Saved • $cachePct% Cache',
                progress: widget.quotaMb > 0 ? total / widget.quotaMb : 0,
              ),
              SizedBox(height: r.dp(16)),
              StorageItemActionCard(
                icon: Icons.auto_fix_high_rounded,
                title: 'Cache',
                subtitle:
                    'Temporary previews and cached files • ${_fmt(_cacheMb)}',
                buttonText: 'Clear Cache',
                enabled: _cacheMb > 0,
                onTap: () => setState(() => _cacheMb = 0),
              ),
              SizedBox(height: r.dp(10)),
              StorageItemActionCard(
                icon: Icons.perm_media_outlined,
                title: 'Saved Media',
                subtitle:
                    'Saved status photos, videos & audio • ${_fmt(_savedMb)}',
                buttonText: 'Clear Media',
                enabled: _savedMb > 0,
                onTap: () => setState(() => _savedMb = 0),
              ),
              SizedBox(height: r.dp(14)),
              StorageActionButton(
                label: 'Confirm & Delete All (${_fmt(total)})',
                icon: Icons.delete_sweep_rounded,
                enabled: total > 0,
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                onPressed: () => setState(() {
                  _cacheMb = 0;
                  _savedMb = 0;
                }),
              ),
              SizedBox(height: r.dp(8)),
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
