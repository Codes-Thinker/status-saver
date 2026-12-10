import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watsapp_status_sever/models/auto_save_settings.dart';
import 'package:watsapp_status_sever/services/auto_save_settings_controller.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/auto_save_scree.dart';

class AutoSaveScreen extends StatelessWidget {
  const AutoSaveScreen({super.key});

  Future<void> _updateSettings(
    BuildContext context,
    AutoSaveSettingsController controller,
    AutoSaveSettings settings,
  ) async {
    final saved = await controller.updateSettings(settings);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.errorMessage ?? 'Could not save this Auto Save setting.',
          ),
          duration: kSnackBarDuration,
        ),
      );
    }
  }

  Widget _buildSettings(
    BuildContext context,
    Responsive r,
    AutoSaveSettingsController controller,
    AutoSaveSettings settings,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        r.horizontalPadding,
        r.dp(8),
        r.horizontalPadding,
        r.dp(24),
      ),
      child: Column(
        children: [
          AutoSaveSectionBox(
            children: [
              AutoSaveOptionRow(
                icon: Icons.bolt_rounded,
                title: 'Enable Auto Save',
                subtitle: 'Save newly viewed statuses automatically',
                trailing: Switch(
                  value: settings.autoSaveEnabled,
                  onChanged: controller.isSaving
                      ? null
                      : (value) => unawaited(
                          _updateSettings(
                            context,
                            controller,
                            settings.copyWith(autoSaveEnabled: value),
                          ),
                        ),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: AppColors.surfaceLight,
                ),
                onTap: controller.isSaving
                    ? null
                    : () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            autoSaveEnabled: !settings.autoSaveEnabled,
                          ),
                        ),
                      ),
              ),
            ],
          ),
          SizedBox(height: r.dp(12)),
          AutoSaveSectionBox(
            header: 'SAVE DESTINATION',
            children: [
              IgnorePointer(
                ignoring: controller.isSaving,
                child: Row(
                  children: [
                    AutoSaveDestChip(
                      label: 'Gallery',
                      icon: Icons.photo_library_outlined,
                      selected:
                          settings.saveDestination ==
                          AutoSaveDestination.gallery,
                      onTap: () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            saveDestination: AutoSaveDestination.gallery,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.dp(10)),
                    AutoSaveDestChip(
                      label: 'Private Folder',
                      icon: Icons.folder_special_outlined,
                      selected:
                          settings.saveDestination ==
                          AutoSaveDestination.privateFolder,
                      onTap: () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            saveDestination: AutoSaveDestination.privateFolder,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: r.dp(12)),
          AutoSaveSectionBox(
            header: 'MEDIA TYPES',
            children: [
              IgnorePointer(
                ignoring: controller.isSaving,
                child: Row(
                  children: [
                    AutoSaveDestChip(
                      label: 'Photos',
                      icon: Icons.image_outlined,
                      selected:
                          settings.autoSaveMediaType ==
                          AutoSaveMediaType.photos,
                      onTap: () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            autoSaveMediaType: AutoSaveMediaType.photos,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.dp(8)),
                    AutoSaveDestChip(
                      label: 'Videos',
                      icon: Icons.videocam_outlined,
                      selected:
                          settings.autoSaveMediaType ==
                          AutoSaveMediaType.videos,
                      onTap: () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            autoSaveMediaType: AutoSaveMediaType.videos,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.dp(8)),
                    AutoSaveDestChip(
                      label: 'Both',
                      icon: Icons.perm_media_outlined,
                      selected:
                          settings.autoSaveMediaType == AutoSaveMediaType.both,
                      onTap: () => unawaited(
                        _updateSettings(
                          context,
                          controller,
                          settings.copyWith(
                            autoSaveMediaType: AutoSaveMediaType.both,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: r.dp(12)),
          AutoSaveSectionBox(
            children: [
              AutoSaveOptionRow(
                icon: Icons.info_outline_rounded,
                title: 'How Auto Save Works',
                subtitle:
                    'Saves viewed statuses when you open the status list or refresh it.',
                trailing: const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final controller = context.watch<AutoSaveSettingsController>();
    final settings = controller.settings;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
        ),
        title: Text(
          'Auto Save',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(20),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child:
            controller.isLoading ||
                (settings == null && controller.errorMessage == null)
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : settings == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage ??
                          'Auto Save settings are unavailable.',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    TextButton(
                      onPressed: () => unawaited(controller.loadSettings()),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            : _buildSettings(context, r, controller, settings),
      ),
    );
  }
}
