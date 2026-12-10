import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/setup_pin_screen.dart';
import 'package:watsapp_status_sever/screens/unlock_vault_screen.dart';
import 'package:watsapp_status_sever/services/privacy_vault_helper.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';
import 'package:watsapp_status_sever/widgets/vault_empty_state.dart';
import 'package:watsapp_status_sever/widgets/privacy_vault_media_tile.dart';

class PrivacyVaultScreen extends StatefulWidget {
  final VaultService? vaultService;

  const PrivacyVaultScreen({super.key, this.vaultService});

  @override
  State<PrivacyVaultScreen> createState() => _PrivacyVaultScreenState();
}

class _PrivacyVaultScreenState extends State<PrivacyVaultScreen> {
  late final VaultService _vaultService = widget.vaultService ?? VaultService();
  late final PrivacyVaultHelper _helper = PrivacyVaultHelper(
    vaultService: _vaultService,
  );

  bool _loading = true;
  bool _unlocked = false;
  bool _flowStarted = false;
  bool _isProcessing = false;
  String? _loadError;
  List<VaultMediaItem> _items = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_flowStarted) {
        _flowStarted = true;
        _startVaultFlow();
      }
    });
  }

  Future<void> _startVaultFlow() async {
    final pinExists = await _vaultService.hasPinCreated();
    if (!mounted) return;

    if (!pinExists) {
      final created = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => SetupPinScreen(vaultService: _vaultService),
        ),
      );
      if (!mounted) return;
      if (created == true) {
        setState(() => _unlocked = true);
        await _refreshItems();
      } else {
        Navigator.of(context).pop();
      }
      return;
    }

    final unlocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UnlockVaultScreen(vaultService: _vaultService),
      ),
    );
    if (!mounted) return;

    if (unlocked == true) {
      setState(() => _unlocked = true);
      await _refreshItems();
      return;
    }

    // Agar user ne "Forgot PIN?" se reset kiya to dobara SetupPinScreen dikhayein
    final pinStillExists = await _vaultService.hasPinCreated();
    if (!mounted) return;
    if (!pinStillExists) {
      final createdAfterReset = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => SetupPinScreen(vaultService: _vaultService),
        ),
      );
      if (!mounted) return;
      if (createdAfterReset == true) {
        setState(() => _unlocked = true);
        await _refreshItems();
        return;
      }
    }

    Navigator.of(context).pop();
  }

  Future<void> _refreshItems() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final items = await _helper.loadItems();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not load Private Vault items: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load Vault items.';
        _loading = false;
      });
    }
  }

  Future<void> _lockVault() async {
    if (!mounted || _isProcessing) return;
    setState(() {
      _unlocked = false;
      _loading = true;
    });
    await _startVaultFlow();
  }

  Future<void> _handleItemAction(
    VaultMediaItem item,
    VaultMediaAction action,
  ) async {
    if (_isProcessing) return;
    final statusProvider = context.read<StatusProvider>();
    if (action == VaultMediaAction.delete && !await _confirmDelete(item)) {
      return;
    }

    setState(() => _isProcessing = true);
    late VaultActionResult result;
    try {
      result = action == VaultMediaAction.moveOut
          ? await _helper.moveOutToSavedMedia(item)
          : await _helper.deleteItem(item);
      if (action == VaultMediaAction.moveOut && result.succeeded) {
        try {
          await statusProvider.refreshSavedStatuses();
        } catch (error, stackTrace) {
          debugPrint(
            'Could not refresh Saved Media after Vault restore: '
            '$error\n$stackTrace',
          );
          result = const VaultActionResult(
            succeeded: true,
            message: 'Moved to Saved Media. Reopen the list to refresh it.',
          );
        }
      }
    } catch (error, stackTrace) {
      debugPrint('Could not complete Vault action: $error\n$stackTrace');
      result = const VaultActionResult(
        succeeded: false,
        message: 'Could not complete this Vault action.',
      );
    }

    await _refreshItems();
    if (!mounted) return;
    setState(() => _isProcessing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message), duration: kSnackBarDuration),
    );
  }

  Future<bool> _confirmDelete(VaultMediaItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.scaffoldBg,
        title: const Text(
          'Delete from Vault?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          '“${item.fileName}” will be permanently deleted from this device.',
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
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Widget _buildUnlockedBody(Responsive r) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _loadError!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(height: r.dp(8)),
            TextButton(
              onPressed: _refreshItems,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) return const VaultEmptyState();

    final statuses = _items.map(vaultItemToStatusItem).toList();
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
      itemCount: _items.length,
      separatorBuilder: (_, _) =>
          Divider(color: AppColors.border.withValues(alpha: 0.6), height: 1),
      itemBuilder: (context, index) {
        final item = _items[index];
        return PrivacyVaultMediaTile(
          item: item,
          actionsEnabled: !_isProcessing,
          onTap: () => openStatusViewer(
            context,
            item: statuses[index],
            statuses: statuses,
            initialIndex: index,
            titleOverride: 'Private Vault',
            showActions: false,
          ),
          onAction: (action) => _handleItemAction(item, action),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Privacy Vault',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_unlocked)
            IconButton(
              tooltip: 'Lock Vault',
              onPressed: _isProcessing ? null : _lockVault,
              icon: const Icon(Icons.lock_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: !_unlocked
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _buildUnlockedBody(r),
      ),
    );
  }
}
