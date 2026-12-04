import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_media_preview.dart';
import 'package:watsapp_status_sever/widgets/status_viewer_action_bar.dart';
import 'package:watsapp_status_sever/widgets/status_viewer_header.dart';

class StatusViewerScreen extends StatefulWidget {
  final StatusItem item;
  final List<StatusItem>? statuses;
  final int initialIndex;
  final String? titleOverride;
  final bool showActions;

  const StatusViewerScreen({
    super.key,
    required this.item,
    this.statuses,
    this.initialIndex = 0,
    this.titleOverride,
    this.showActions = true,
  });

  @override
  State<StatusViewerScreen> createState() => _StatusViewerScreenState();
}

class _StatusViewerScreenState extends State<StatusViewerScreen> {
  final StatusExportService _exportService = StatusExportService();
  late final List<StatusItem> _statuses;
  late final PageController _pageController;
  late int _currentIndex;
  bool _isSaving = false;
  bool _isSharing = false;

  StatusItem get _currentItem => _statuses[_currentIndex];

  @override
  void initState() {
    super.initState();
    _statuses = widget.statuses == null || widget.statuses!.isEmpty
        ? [widget.item]
        : List<StatusItem>.unmodifiable(widget.statuses!);
    _currentIndex = widget.initialIndex.clamp(0, _statuses.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _saveStatus() async {
    if (_isSaving || _currentItem.isSaved) return;
    final item = _currentItem;
    setState(() => _isSaving = true);

    final result = await context.read<StatusProvider>().saveStatus(item.id);
    if (!mounted) return;

    setState(() => _isSaving = false);
    _showMessage(result.message);
  }

  Future<void> _shareStatus() async {
    if (_isSharing) return;
    final item = _currentItem;
    setState(() => _isSharing = true);

    final result = await _exportService.shareStatus(item);
    if (!mounted) return;

    setState(() => _isSharing = false);
    _showMessage(result.message);
  }

  Future<void> _toggleFavorite() async {
    final item = _currentItem;
    try {
      final isFavorite = await context.read<StatusProvider>().toggleFavorite(
        item.id,
      );
      if (!mounted) return;
      _showMessage(
        isFavorite ? 'Added to favorites' : 'Removed from favorites',
      );
    } catch (error, stackTrace) {
      debugPrint('Could not update favorite status: $error\n$stackTrace');
      if (mounted) _showMessage('Could not update favorites.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
          duration: kSnackBarDuration,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final item = _currentItem;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: StatusViewerHeader(
        item: item,
        current: _currentIndex + 1,
        total: _statuses.length,
        titleOverride: widget.titleOverride,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _statuses.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) => StatusMediaPreview(
                  key: ValueKey(_statuses[index].id),
                  item: _statuses[index],
                ),
              ),
            ),
            if (widget.showActions) ...[
              StatusViewerActionBar(
                isSaved: item.isSaved,
                isFavorite: item.isFavorite,
                isSaving: _isSaving,
                isSharing: _isSharing,
                onSave: _saveStatus,
                onShare: _shareStatus,
                onFavorite: _toggleFavorite,
              ),
              SizedBox(height: r.dp(4)),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> openStatusViewer(
  BuildContext context, {
  required StatusItem item,
  List<StatusItem>? statuses,
  int initialIndex = 0,
  String? titleOverride,
  bool showActions = true,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => StatusViewerScreen(
        item: item,
        statuses: statuses,
        initialIndex: initialIndex,
        titleOverride: titleOverride,
        showActions: showActions,
      ),
    ),
  );
}
