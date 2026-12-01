import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/screens/storage_cleanup.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/setting_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saveToGallery = true;
  bool _waConnected = false;
  bool _waBizConnected = false;
  String _storageSummary = '2.4 MB used • Clear cache & saved files';

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(message),
        duration: const Duration(seconds: 1),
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
                title: 'Save to Gallery',
                subtitle: 'Show saved statuses in Gallery',
                value: _saveToGallery,
                onChanged: (val) {
                  setState(() => _saveToGallery = val);
                  _showSnack(
                    val
                        ? 'Save to Gallery enabled'
                        : 'Save to Gallery disabled',
                  );
                },
              ),
              SizedBox(height: r.dp(10)),
              SettingsNavTile(
                icon: Icons.folder_open_rounded,
                accentColor: AppColors.waGreen,
                badgeText: _waConnected ? 'ACTIVE' : 'SETUP',
                title: 'WhatsApp Access',
                subtitle: _waConnected ? 'Connected' : 'Not connected',
                subtitleColor: _waConnected
                    ? AppColors.waGreen
                    : AppColors.vaultAmber,
                onTap: () {
                  setState(() => _waConnected = !_waConnected);
                  _showSnack('WhatsApp folder access updated');
                },
              ),
              SizedBox(height: r.dp(10)),
              SettingsNavTile(
                icon: Icons.business_center_outlined,
                accentColor: AppColors.waBusinessTeal,
                badgeText: _waBizConnected ? 'ACTIVE' : 'SETUP',
                title: 'WhatsApp Business Access',
                subtitle: _waBizConnected ? 'Connected' : 'Not connected',
                subtitleColor: _waBizConnected
                    ? AppColors.waBusinessTeal
                    : AppColors.vaultAmber,
                onTap: () {
                  setState(() => _waBizConnected = !_waBizConnected);
                  _showSnack('WhatsApp Business folder access updated');
                },
              ),

              SizedBox(height: r.dp(10)),
              const SettingsGroupLabel(title: 'Data & Privacy'),
              SettingsNavTile(
                icon: Icons.storage_rounded,
                accentColor: AppColors.savedBlue,
                title: 'Storage',
                subtitle: _storageSummary,
                onTap: () => showStorageCleanupSheet(context),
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
