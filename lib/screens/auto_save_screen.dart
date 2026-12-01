import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/auto_save_scree.dart';

class AutoSaveScreen extends StatefulWidget {
  const AutoSaveScreen({super.key});

  @override
  State<AutoSaveScreen> createState() => _AutoSaveScreenState();
}

class _AutoSaveScreenState extends State<AutoSaveScreen> {
  bool _autoSaveOn = false;
  bool _saveToGallery = true;
  bool _savePhotos = true;
  bool _saveVideos = true;

  Widget _switch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.primary,
      inactiveThumbColor: AppColors.textSecondary,
      inactiveTrackColor: AppColors.surfaceLight,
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
        child: SingleChildScrollView(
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
                    trailing: _switch(
                      _autoSaveOn,
                      (v) => setState(() => _autoSaveOn = v),
                    ),
                    onTap: () => setState(() => _autoSaveOn = !_autoSaveOn),
                  ),
                ],
              ),
              SizedBox(height: r.dp(12)),
              AutoSaveSectionBox(
                header: 'SAVE DESTINATION',
                children: [
                  Row(
                    children: [
                      AutoSaveDestChip(
                        label: 'Gallery',
                        icon: Icons.photo_library_outlined,
                        selected: _saveToGallery,
                        onTap: () => setState(() => _saveToGallery = true),
                      ),
                      SizedBox(width: r.dp(10)),
                      AutoSaveDestChip(
                        label: 'Private Folder',
                        icon: Icons.folder_special_outlined,
                        selected: !_saveToGallery,
                        onTap: () => setState(() => _saveToGallery = false),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: r.dp(12)),
              AutoSaveSectionBox(
                header: 'MEDIA TYPES',
                children: [
                  AutoSaveOptionRow(
                    icon: Icons.image_outlined,
                    title: 'Photos',
                    trailing: _switch(
                      _savePhotos,
                      (v) => setState(() => _savePhotos = v),
                    ),
                    onTap: () => setState(() => _savePhotos = !_savePhotos),
                  ),
                  AutoSaveOptionRow(
                    icon: Icons.videocam_outlined,
                    title: 'Videos',
                    trailing: _switch(
                      _saveVideos,
                      (v) => setState(() => _saveVideos = v),
                    ),
                    onTap: () => setState(() => _saveVideos = !_saveVideos),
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
                        'Checks viewed WhatsApp statuses every ~15 mins. Battery saver may delay background checks.',
                    trailing: const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
