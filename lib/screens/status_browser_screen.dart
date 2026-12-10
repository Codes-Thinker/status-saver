import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/services/status_permission_service.dart';
import 'package:watsapp_status_sever/services/whatsapp_status_service.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/custom_button.dart';
import 'package:watsapp_status_sever/widgets/empty_state_view.dart';
import 'package:watsapp_status_sever/widgets/media_switcher.dart';
import 'package:watsapp_status_sever/widgets/status_grid_item.dart';
import 'package:watsapp_status_sever/widgets/status_permission_dialog.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import '../models/status_item.dart';
import '../providers/status_provider.dart';

class StatusBrowserScreen extends StatefulWidget {
  final StatusSource source;

  const StatusBrowserScreen({super.key, required this.source});

  @override
  State<StatusBrowserScreen> createState() => _StatusBrowserScreenState();
}

class _StatusBrowserScreenState extends State<StatusBrowserScreen>
    with WidgetsBindingObserver {
  final StatusPermissionService _permissionService = StatusPermissionService();
  late final WhatsAppStatusService _statusService = WhatsAppStatusService(
    permissionService: _permissionService,
  );

  int _selectedTypeIndex = 0; // 0 = Photos, 1 = Videos
  bool _loading = true;
  bool _savingSelection = false;
  bool _needsPermission = false;
  String? _statusMessage;

  String get _screenTitle => widget.source == StatusSource.whatsappBusiness
      ? 'WhatsApp Business'
      : 'WhatsApp Status';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStatuses());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted && !_loading) {
      _loadStatuses();
    }
  }

  Future<void> _loadStatuses() async {
    setState(() {
      _loading = true;
      _needsPermission = false;
      _statusMessage = null;
    });

    await context.read<StatusProvider>().initialize();
    final result = await _statusService.load(widget.source);
    if (!mounted) return;

    if (result.access == StatusAccess.granted) {
      context.read<StatusProvider>().setSourceItems(
        widget.source,
        result.items,
      );
      unawaited(_autoSaveStatuses(result.items));
    }

    setState(() {
      _loading = false;
      _needsPermission = result.needsPermission;
      _statusMessage = result.message;
    });
  }

  Future<void> _autoSaveStatuses(List<StatusItem> items) async {
    try {
      await context.read<StatusProvider>().autoSaveStatuses(items);
    } catch (error, stackTrace) {
      debugPrint('Could not run auto-save: $error\n$stackTrace');
    }
  }

  Future<void> _allowAccess() async {
    setState(() => _loading = true);
    try {
      await requestStatusFolderAccess(
        context,
        permissionService: _permissionService,
        promptKind: StatusPermissionPromptKind.browseStatuses,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Could not complete status access request: $error\n$stackTrace',
      );
    }
    if (!mounted) return;
    await _loadStatuses();
  }

  String _saveResultMessage(SaveStatusesResult result) {
    if (result.savedCount == 0) return 'Could not save selected statuses.';
    final label = result.savedCount == 1 ? 'status' : 'statuses';
    var message = '${result.savedCount} $label saved!';
    if (result.galleryFailures > 0) {
      message += ' ${result.galleryFailures} could not be exported to Gallery.';
    }
    if (result.saveFailures > 0) {
      message += ' ${result.saveFailures} could not be saved.';
    }
    return message;
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), duration: kSnackBarDuration));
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
                icon: const Icon(CupertinoIcons.refresh),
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
                                  openStatusViewer(
                                    context,
                                    item: item,
                                    statuses: items,
                                    initialIndex: index,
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
                    label: _savingSelection
                        ? 'Saving...'
                        : 'Save ($selectedCount)',
                    icon: Icons.download_rounded,
                    onPressed: () async {
                      if (_savingSelection) return;
                      setState(() => _savingSelection = true);
                      try {
                        final result = await statusProvider
                            .saveSelectedStatuses();
                        if (!mounted || !context.mounted) return;
                        setState(() => _savingSelection = false);
                        _showSnack(context, _saveResultMessage(result));
                      } catch (error, stackTrace) {
                        debugPrint(
                          'Could not save selected statuses: '
                          '$error\n$stackTrace',
                        );
                        if (!mounted || !context.mounted) return;
                        setState(() => _savingSelection = false);
                        _showSnack(
                          context,
                          'Could not save selected statuses.',
                        );
                      }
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
