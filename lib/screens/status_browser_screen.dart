import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/services/whatsapp_status_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/custom_button.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/media_switcher.dart';
import 'package:watsapp_status_sever/widgets/status_grid_item.dart';
import '../models/status_item.dart';
import '../providers/status_provider.dart';

class StatusBrowserScreen extends StatefulWidget {
  final StatusSource source;

  const StatusBrowserScreen({super.key, required this.source});

  @override
  State<StatusBrowserScreen> createState() => _StatusBrowserScreenState();
}

class _StatusBrowserScreenState extends State<StatusBrowserScreen> {
  final WhatsAppStatusService _statusService = WhatsAppStatusService();

  int _selectedTypeIndex = 0; // 0 = Photos, 1 = Videos
  bool _loading = true;
  bool _needsPermission = false;
  String? _statusMessage;

  String get _screenTitle => widget.source == StatusSource.whatsappBusiness
      ? 'WhatsApp Business'
      : 'WhatsApp Status';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStatuses());
  }

  Future<void> _loadStatuses() async {
    setState(() {
      _loading = true;
      _needsPermission = false;
      _statusMessage = null;
    });

    final result = await _statusService.load(widget.source);
    if (!mounted) return;

    if (result.access == StatusAccess.granted) {
      context.read<StatusProvider>().setSourceItems(widget.source, result.items);
    }

    setState(() {
      _loading = false;
      _needsPermission = result.needsPermission;
      _statusMessage = result.message;
    });
  }

  Future<void> _allowAccess() async {
    setState(() => _loading = true);
    await _statusService.requestAccess();
    if (!mounted) return;
    await _loadStatuses();
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(msg),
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

    final items = statusProvider.getBySource(widget.source, mediaType);
    final selectedCount = statusProvider.selectedIds.length;
    final isSelectionMode = statusProvider.isSelectionMode;

    return PopScope(
      canPop: !isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isSelectionMode) {
          statusProvider.clearSelection();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: isSelectionMode
              ? IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: statusProvider.clearSelection,
                )
              : IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () {
                    statusProvider.clearSelection();
                    Navigator.of(context).pop();
                  },
                ),
          title: Text(
            isSelectionMode ? '$selectedCount selected' : _screenTitle,
            style: TextStyle(fontSize: r.sp(18)),
          ),
          actions: [
            if (!isSelectionMode)
              IconButton(
                tooltip: 'Refresh statuses',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: _loading ? null : _loadStatuses,
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              r.horizontalPadding,
              r.dp(8),
              r.horizontalPadding,
              r.dp(14),
            ),
            child: Column(
              children: [
                MediaTypeSwitcher(
                  selectedIndex: _selectedTypeIndex,
                  onChanged: (idx) {
                    statusProvider.clearSelection();
                    setState(() => _selectedTypeIndex = idx);
                  },
                ),
                SizedBox(height: r.dp(14)),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _needsPermission
                      ? EmptyStateView(
                          icon: Icons.folder_off_outlined,
                          title: 'Storage access needed',
                          subtitle:
                              _statusMessage ??
                              'Allow storage access to read WhatsApp statuses.',
                          actionLabel: 'Allow access',
                          onAction: _allowAccess,
                        )
                      : items.isEmpty
                      ? EmptyStateView(
                          icon: mediaType == MediaType.photo
                              ? Icons.photo_library_outlined
                              : Icons.videocam_outlined,
                          title: 'No statuses found',
                          subtitle:
                              _statusMessage ??
                              'View statuses inside $_screenTitle first, then refresh here',
                          actionLabel: 'Refresh',
                          onAction: _loadStatuses,
                        )
                      : GridView.builder(
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: r.isTablet ? 4 : 3,
                                mainAxisSpacing: r.dp(8),
                                crossAxisSpacing: r.dp(8),
                                childAspectRatio: 0.78,
                              ),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isSelected = statusProvider.selectedIds
                                .contains(item.id);

                            return StatusGridItem(
                              item: item,
                              isSelected: isSelected,
                              isSelectionMode: isSelectionMode,
                              onSelectToggle: () =>
                                  statusProvider.toggleSelection(item.id),
                              onLongPress: () =>
                                  statusProvider.toggleSelection(item.id),
                              onTap: () {
                                if (isSelectionMode) {
                                  statusProvider.toggleSelection(item.id);
                                } else {
                                  _showSnack(
                                    context,
                                    'Preview: ${item.fileName}',
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
                if (isSelectionMode) ...[
                  SizedBox(height: r.dp(12)),
                  PrimaryActionButton(
                    label: 'Save ($selectedCount)',
                    icon: Icons.download_rounded,
                    onPressed: () {
                      final count = selectedCount;
                      statusProvider.saveSelectedStatuses();
                      _showSnack(
                        context,
                        '$count ${count == 1 ? 'status' : 'statuses'} saved!',
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
