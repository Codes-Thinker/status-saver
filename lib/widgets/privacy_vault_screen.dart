import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/setup_pin_screen.dart';
import 'package:watsapp_status_sever/screens/unlock_vault_screen.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/screens/status_viewer_screen.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/utils/vault_status_mapper.dart';
import 'package:watsapp_status_sever/widgets/vault_empty_state.dart';

class PrivacyVaultScreen extends StatefulWidget {
  final VaultService? vaultService;

  const PrivacyVaultScreen({super.key, this.vaultService});

  @override
  State<PrivacyVaultScreen> createState() => _PrivacyVaultScreenState();
}

class _PrivacyVaultScreenState extends State<PrivacyVaultScreen> {
  late final VaultService _vaultService = widget.vaultService ?? VaultService();

  bool _loading = true;
  bool _unlocked = false;
  bool _flowStarted = false;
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
        final items = await _vaultService.loadVaultItems();
        if (!mounted) return;
        setState(() {
          _unlocked = true;
          _items = items;
          _loading = false;
        });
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
      final items = await _vaultService.loadVaultItems();
      if (!mounted) return;
      setState(() {
        _unlocked = true;
        _items = items;
        _loading = false;
      });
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
        final items = await _vaultService.loadVaultItems();
        if (!mounted) return;
        setState(() {
          _unlocked = true;
          _items = items;
          _loading = false;
        });
        return;
      }
    }

    Navigator.of(context).pop();
  }

  Future<void> _lockVault() async {
    if (!mounted) return;
    setState(() {
      _unlocked = false;
      _loading = true;
    });
    await _startVaultFlow();
  }

  Future<void> _restoreItem(VaultMediaItem item) async {
    try {
      final restored = await _vaultService.restoreVaultItem(item.id);
      if (!mounted) return;

      final galleryResult = await context
          .read<StatusProvider>()
          .restoreFromVault(vaultItemToStatusItem(restored, isInVault: false));
      if (!mounted) return;
      setState(() {
        _items = _items.where((current) => current.id != item.id).toList();
      });
      final message = galleryResult == null
          ? 'Moved back to Saved Media'
          : galleryResult.ok
          ? 'Moved back to Saved Media and Gallery'
          : 'Moved back, but could not save to Gallery';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error, stackTrace) {
      debugPrint('Could not restore vault item: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not restore ${item.fileName}.')),
      );
    }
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
              onPressed: _lockVault,
              icon: const Icon(Icons.lock_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading || !_unlocked
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _buildUnlockedBody(r),
      ),
    );
  }

  Widget _buildUnlockedBody(Responsive r) {
    if (_items.isEmpty) {
      return const VaultEmptyState();
    }

    final statuses = _items.map(vaultItemToStatusItem).toList();
    return GridView.builder(
      padding: EdgeInsets.all(r.horizontalPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: r.dp(8),
        mainAxisSpacing: r.dp(8),
      ),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => openStatusViewer(
                context,
                item: statuses[index],
                statuses: statuses,
                initialIndex: index,
                titleOverride: 'Private Vault',
                showActions: false,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(r.dp(12)),
                child: item.type == VaultMediaType.image
                    ? Image.file(
                        File(item.filePath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.surfaceCard,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.surfaceCard,
                        child: const Icon(
                          Icons.videocam_rounded,
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
            Positioned(
              top: r.dp(4),
              right: r.dp(4),
              child: Tooltip(
                message: 'Move back to Saved Media',
                child: InkWell(
                  onTap: () => _restoreItem(item),
                  child: Container(
                    padding: EdgeInsets.all(r.dp(4)),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.undo_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
