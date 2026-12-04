import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/providers/status_provider.dart';
import 'package:watsapp_status_sever/screens/storage_cleanup.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/setting_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppStorageService _storageService = AppStorageService();

  bool _autoSaveEnabled = false;
  bool _settingsLoaded = false;
  bool _updatingAutoSave = false;
  String _storageSummary = 'Calculating storage...';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final enabled = await _storageService.getAutoSaveEnabled();
      if (mounted) setState(() => _autoSaveEnabled = enabled);
    } catch (error, stackTrace) {
      debugPrint('Could not load auto-save setting: $error\n$stackTrace');
      if (mounted) _showSnack('Could not load the Save to Gallery setting.');
    } finally {
      if (mounted) setState(() => _settingsLoaded = true);
    }

    await _refreshStorageSummary();
  }

  Future<void> _refreshStorageSummary() async {
    try {
      final usage = await _storageService.getStorageUsage();
      if (!mounted) return;
      setState(() {
        _storageSummary =
            '${AppStorageService.formatBytes(usage.totalBytes)} used • '
            '${AppStorageService.formatBytes(usage.savedMediaBytes)} saved • '
            '${AppStorageService.formatBytes(usage.cacheBytes)} cache';
      });
    } catch (error, stackTrace) {
      debugPrint('Could not calculate app storage: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _storageSummary = 'Storage usage unavailable');
      _showSnack('Could not calculate app storage.');
    }
  }

  Future<void> _setAutoSaveEnabled(bool enabled) async {
    if (!_settingsLoaded || _updatingAutoSave) return;

    final previousValue = _autoSaveEnabled;
    setState(() {
      _autoSaveEnabled = enabled;
      _updatingAutoSave = true;
    });

    try {
      await _storageService.setAutoSaveEnabled(enabled);
      if (!mounted) return;
      setState(() => _updatingAutoSave = false);
      _showSnack(enabled ? 'Auto Save enabled' : 'Auto Save disabled');
    } catch (error, stackTrace) {
      debugPrint('Could not save auto-save setting: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _autoSaveEnabled = previousValue;
        _updatingAutoSave = false;
      });
      _showSnack('Could not save this setting.');
    }
  }

  Future<void> _openStorageCleanup() async {
    final statusProvider = context.read<StatusProvider>();
    await showStorageCleanupSheet(
      context,
      storageService: _storageService,
      onSavedMediaCleared: statusProvider.clearSavedStatuses,
    );
    if (!mounted) return;
    await _refreshStorageSummary();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(message, style: const TextStyle(color: Colors.black)),
        duration: kSnackBarDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
            size: r.dp(22),
          ),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(20),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            r.horizontalPadding,
            r.dp(6),
            r.horizontalPadding,
            r.dp(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsGroupLabel(title: 'Gallery & Folders'),
              SettingsSwitchTile(
                icon: Icons.photo_library_outlined,
                accentColor: AppColors.primary,
                title: 'Auto Save',
                subtitle: 'Save viewed statuses to the selected destination',
                value: _autoSaveEnabled,
                enabled: _settingsLoaded && !_updatingAutoSave,
                onChanged: _setAutoSaveEnabled,
              ),
              SizedBox(height: r.dp(10)),
              const SettingsGroupLabel(title: 'Data & Privacy'),
              SettingsNavTile(
                icon: Icons.storage_rounded,
                accentColor: AppColors.savedBlue,
                title: 'Storage',
                subtitle: _storageSummary,
                onTap: _openStorageCleanup,
              ),
              SizedBox(height: r.dp(10)),
              SettingsNavTile(
                icon: Icons.shield_outlined,
                accentColor: AppColors.makerPurple,
                title: 'Privacy Policy',
                subtitle: 'How we handle your data',
                onTap: () => _showSnack('Opening Privacy Policy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
