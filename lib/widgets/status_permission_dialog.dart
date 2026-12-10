import 'dart:async';

import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/status_permission_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';

enum StatusPermissionPromptKind { firstLaunch, browseStatuses, postToStatus }

Future<StatusAccess> requestStatusFolderAccess(
  BuildContext context, {
  required StatusPermissionService permissionService,
  required StatusPermissionPromptKind promptKind,
}) async {
  var access = await permissionService.checkAccess();
  if (!context.mounted) return access;
  if (access == StatusAccess.granted || access == StatusAccess.unsupported) {
    return access;
  }

  if (access == StatusAccess.permanentlyDenied) {
    return _showSettingsPrompt(context, permissionService, access);
  }

  final shouldRequest = await _showRequestPrompt(context, promptKind);
  if (!context.mounted || shouldRequest != true) return access;

  access = await permissionService.requestAccess();
  if (!context.mounted) return access;
  if (access == StatusAccess.granted) return access;
  if (access == StatusAccess.permanentlyDenied) {
    return _showSettingsPrompt(context, permissionService, access);
  }
  return access;
}

Future<bool?> _showRequestPrompt(
  BuildContext context,
  StatusPermissionPromptKind promptKind,
) {
  final isFirstLaunch = promptKind == StatusPermissionPromptKind.firstLaunch;
  final isPost = promptKind == StatusPermissionPromptKind.postToStatus;
  final title = isPost ? 'Permission required' : 'Access WhatsApp statuses?';
  final description = isPost
      ? 'Status Saver checks status-folder access before opening WhatsApp. '
            'This access lets the app read WhatsApp and WhatsApp Business '
            'status folders. You can cancel and stay on this screen.'
      : 'Status Saver needs access to WhatsApp and WhatsApp Business status '
            'folders to display and save statuses you have viewed. '
            'You can choose Not Now and continue using the rest of the app.';

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      icon: const Icon(Icons.folder_shared_outlined, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        description,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            isFirstLaunch ? 'Not Now' : 'Cancel',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(isFirstLaunch ? 'Allow Permission' : 'Grant Permission'),
        ),
      ],
    ),
  );
}

Future<StatusAccess> _showSettingsPrompt(
  BuildContext context,
  StatusPermissionService permissionService,
  StatusAccess currentAccess,
) async {
  final shouldOpenSettings = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      icon: const Icon(Icons.settings_outlined, color: AppColors.primary),
      title: const Text(
        'Status access is turned off',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: const Text(
        'Enable status-folder access in Android settings to read WhatsApp '
        'statuses. You can cancel and continue using the rest of the app.',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Open Settings'),
        ),
      ],
    ),
  );

  if (!context.mounted || shouldOpenSettings != true) return currentAccess;

  final resumeObserver = _SettingsResumeObserver();
  WidgetsBinding.instance.addObserver(resumeObserver);
  try {
    final opened = await permissionService.openPermissionSettings();
    if (!opened) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Could not open permission settings.')),
        );
      }
      return currentAccess;
    }
    await resumeObserver.waitForResume();
  } catch (error, stackTrace) {
    debugPrint(
      'Could not complete status permission settings flow: '
      '$error\n$stackTrace',
    );
    return currentAccess;
  } finally {
    WidgetsBinding.instance.removeObserver(resumeObserver);
  }

  if (!context.mounted) return currentAccess;
  return permissionService.checkAccess();
}

class _SettingsResumeObserver with WidgetsBindingObserver {
  final Completer<void> _resumed = Completer<void>();
  bool _leftApp = false;

  Future<void> waitForResume() => _resumed.future;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _leftApp = true;
    } else if (state == AppLifecycleState.resumed &&
        _leftApp &&
        !_resumed.isCompleted) {
      _resumed.complete();
    }
  }
}
