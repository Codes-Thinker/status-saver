import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum StatusAccess { granted, denied, permanentlyDenied, unsupported }

class StatusPermissionService {
  final DeviceInfoPlugin _deviceInfo;

  StatusPermissionService({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  /// Checks access required to inspect shared WhatsApp status folders.
  Future<StatusAccess> checkAccess() async {
    if (!Platform.isAndroid) return StatusAccess.unsupported;

    try {
      final permission = await _storagePermission();
      final status = await permission.status;
      if (status.isGranted) return StatusAccess.granted;
      if (status.isPermanentlyDenied) return StatusAccess.permanentlyDenied;
      return StatusAccess.denied;
    } catch (error, stackTrace) {
      debugPrint(
        'Could not check status-folder permission: $error\n$stackTrace',
      );
      return StatusAccess.denied;
    }
  }

  /// Requests access and opens app settings when Android permanently denies it.
  Future<StatusAccess> requestAccess() async {
    if (!Platform.isAndroid) return StatusAccess.unsupported;

    try {
      final permission = await _storagePermission();
      var status = await permission.status;
      if (status.isPermanentlyDenied) {
        await openAppSettings();
        return StatusAccess.permanentlyDenied;
      }

      status = await permission.request();
      if (status.isGranted) return StatusAccess.granted;
      if (status.isPermanentlyDenied) {
        await openAppSettings();
        return StatusAccess.permanentlyDenied;
      }
      return StatusAccess.denied;
    } catch (error, stackTrace) {
      debugPrint(
        'Could not request status-folder permission: $error\n$stackTrace',
      );
      return StatusAccess.denied;
    }
  }

  // Android 11+ requires all-files access to inspect another app's status folder.
  Future<Permission> _storagePermission() async {
    final androidInfo = await _deviceInfo.androidInfo;
    return androidInfo.version.sdkInt >= 30
        ? Permission.manageExternalStorage
        : Permission.storage;
  }
}
