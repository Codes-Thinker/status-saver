import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum WhatsAppTargetType { personal, business }

class WhatsAppTarget {
  final String packageName;
  final String name;
  final WhatsAppTargetType type;

  const WhatsAppTarget({
    required this.packageName,
    required this.name,
    required this.type,
  });
}

class WhatsAppTargetService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.watsapp_status_sever/whatsapp_targets',
  );

  static const List<WhatsAppTarget> _supportedTargets = [
    WhatsAppTarget(
      packageName: 'com.whatsapp',
      name: 'WhatsApp',
      type: WhatsAppTargetType.personal,
    ),
    WhatsAppTarget(
      packageName: 'com.whatsapp.w4b',
      name: 'Business',
      type: WhatsAppTargetType.business,
    ),
  ];

  Future<List<WhatsAppTarget>> getInstalledTargets() async {
    _ensureAndroid();
    try {
      final packages = await _channel.invokeListMethod<String>(
        'getInstalledWhatsAppPackages',
      );
      if (packages == null) {
        throw PlatformException(
          code: 'EMPTY_PACKAGE_RESULT',
          message: 'Could not check installed WhatsApp apps.',
        );
      }

      debugPrint('WhatsApp packages detected: ${packages.join(', ')}');
      return filterInstalledPackages(packages);
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'WhatsApp package detection failed: code=${error.code}, '
        'message=${error.message}, details=${error.details}\n$stackTrace',
      );
      rethrow;
    }
  }

  static List<WhatsAppTarget> filterInstalledPackages(
    Iterable<String> packages,
  ) {
    return _supportedTargets
        .where((target) => packages.contains(target.packageName))
        .toList(growable: false);
  }

  Future<void> shareFileToTarget({
    required String packageName,
    required String filePath,
    required String mimeType,
  }) async {
    _ensureAndroid();
    if (!_supportedTargets.any((target) => target.packageName == packageName)) {
      throw ArgumentError.value(packageName, 'packageName', 'Unsupported app.');
    }
    if (!mimeType.startsWith('image/') && !mimeType.startsWith('video/')) {
      throw ArgumentError.value(
        mimeType,
        'mimeType',
        'Unsupported media type.',
      );
    }

    debugPrint(
      'Sending WhatsApp share request: package=$packageName, '
      'filePath=$filePath, mimeType=$mimeType',
    );
    try {
      await _channel.invokeMethod<void>('shareFileToWhatsApp', {
        'packageName': packageName,
        'filePath': filePath,
        'mimeType': mimeType,
      });
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'WhatsApp MethodChannel failed: code=${error.code}, '
        'message=${error.message}, details=${error.details}\n$stackTrace',
      );
      rethrow;
    }
  }

  void _ensureAndroid() {
    if (!Platform.isAndroid) {
      throw UnsupportedError(
        'WhatsApp status sharing is available on Android.',
      );
    }
  }
}
