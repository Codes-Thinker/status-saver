import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';
import 'package:watsapp_status_sever/models/status_item.dart';

class PinVerifyResult {
  final bool isUnlocked;
  final String? errorMessage;
  final int remainingAttempts;
  final Duration? lockoutRemaining;

  const PinVerifyResult({
    required this.isUnlocked,
    this.errorMessage,
    this.remainingAttempts = 5,
    this.lockoutRemaining,
  });
}

class VaultService {
  static const int pinLength = 4;
  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  static const String _keyPinHash = 'vault_pin_pbkdf2_hash_v1';
  static const String _keyPinSalt = 'vault_pin_salt_v1';
  static const String _keyFailedCount = 'vault_failed_attempts_v1';
  static const String _keyLockoutUntil = 'vault_lockout_until_v1';
  static const String _vaultFolderName = 'privacy_vault_media';
  static const String _indexFileName = 'vault_index.json';

  final FlutterSecureStorage _secureStorage;
  final Random _random;
  final Directory? supportDirectory;

  VaultService({
    FlutterSecureStorage? secureStorage,
    Random? random,
    this.supportDirectory,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _random = random ?? Random.secure();

  static bool isValidFourDigitPin(String pin) {
    return RegExp(r'^\d{4}$').hasMatch(pin);
  }

  Future<bool> hasPinCreated() async {
    try {
      final hash = await _secureStorage.read(key: _keyPinHash);
      final salt = await _secureStorage.read(key: _keyPinSalt);
      return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> savePin(String pin) async {
    if (!isValidFourDigitPin(pin)) {
      throw ArgumentError('PIN must be exactly 4 digits.');
    }

    final saltBytes = _generateSalt(16);
    final derivedKey = await _derivePinKey(pin: pin, salt: saltBytes);

    await _secureStorage.write(
      key: _keyPinSalt,
      value: base64Encode(saltBytes),
    );
    await _secureStorage.write(
      key: _keyPinHash,
      value: base64Encode(derivedKey),
    );
    await _resetAttemptState();
  }

  Future<PinVerifyResult> verifyPin(String pin) async {
    if (!isValidFourDigitPin(pin)) {
      return const PinVerifyResult(
        isUnlocked: false,
        errorMessage: 'Enter a 4-digit numeric PIN.',
      );
    }

    final lockoutUntil = await _readLockoutUntil();
    final now = DateTime.now();
    if (lockoutUntil != null && now.isBefore(lockoutUntil)) {
      final remaining = lockoutUntil.difference(now);
      return PinVerifyResult(
        isUnlocked: false,
        lockoutRemaining: remaining,
        remainingAttempts: 0,
        errorMessage:
            'Too many failed attempts. Try again in ${remaining.inSeconds.clamp(1, 30)}s.',
      );
    }

    final storedHashB64 = await _secureStorage.read(key: _keyPinHash);
    final storedSaltB64 = await _secureStorage.read(key: _keyPinSalt);

    if (storedHashB64 == null || storedSaltB64 == null) {
      return const PinVerifyResult(
        isUnlocked: false,
        errorMessage: 'No PIN found. Create a 4-digit PIN first.',
      );
    }

    final saltBytes = base64Decode(storedSaltB64);
    final expectedHash = base64Decode(storedHashB64);
    final actualHash = await _derivePinKey(pin: pin, salt: saltBytes);

    if (_constantTimeEquals(expectedHash, actualHash)) {
      await _resetAttemptState();
      return const PinVerifyResult(
        isUnlocked: true,
        remainingAttempts: maxFailedAttempts,
      );
    }

    final currentFailed = await _readFailedAttempts() + 1;
    if (currentFailed >= maxFailedAttempts) {
      final until = DateTime.now().add(lockoutDuration);
      await _secureStorage.write(key: _keyFailedCount, value: '0');
      await _secureStorage.write(
        key: _keyLockoutUntil,
        value: until.toIso8601String(),
      );
      return PinVerifyResult(
        isUnlocked: false,
        remainingAttempts: 0,
        lockoutRemaining: lockoutDuration,
        errorMessage:
            'Incorrect PIN. Locked for ${lockoutDuration.inSeconds} seconds.',
      );
    }

    await _secureStorage.write(
      key: _keyFailedCount,
      value: currentFailed.toString(),
    );
    final left = maxFailedAttempts - currentFailed;
    return PinVerifyResult(
      isUnlocked: false,
      remainingAttempts: left,
      errorMessage: 'Incorrect PIN. $left attempt${left == 1 ? '' : 's'} left.',
    );
  }

  Future<void> resetPin() async {
    await _secureStorage.delete(key: _keyPinHash);
    await _secureStorage.delete(key: _keyPinSalt);
    await _resetAttemptState();
  }

  Future<Directory> getVaultDirectory() async {
    final baseDir = await _getSupportDirectory();
    final vaultDir = Directory('${baseDir.path}/$_vaultFolderName');
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }
    return vaultDir;
  }

  Future<List<VaultMediaItem>> loadVaultItems() async {
    try {
      return await _readVaultItems();
    } catch (error, stackTrace) {
      debugPrint('Could not load vault items: $error\n$stackTrace');
      return [];
    }
  }

  Future<VaultMediaItem> addStatusToVault(StatusItem status) {
    return _addFileToVault(
      sourceFile: File(status.path),
      type: status.type == MediaType.video
          ? VaultMediaType.video
          : VaultMediaType.image,
      sourceStatusId: status.id,
      source: status.source,
      statusDate: status.date,
      isFavorite: status.isFavorite,
    );
  }

  Future<VaultMediaItem> moveFileToVault({
    required File sourceFile,
    required VaultMediaType type,
  }) {
    return _addFileToVault(sourceFile: sourceFile, type: type);
  }

  Future<VaultMediaItem> _addFileToVault({
    required File sourceFile,
    required VaultMediaType type,
    String? sourceStatusId,
    StatusSource? source,
    String? statusDate,
    bool isFavorite = false,
  }) async {
    final current = await _readVaultItems();
    if (sourceStatusId != null) {
      for (final item in current) {
        if (item.sourceStatusId == sourceStatusId) return item;
      }
    }

    if (!await sourceFile.exists()) {
      throw const FileSystemException('Selected status file does not exist.');
    }
    final sourceStat = await sourceFile.stat();
    if (sourceStat.size <= 0) {
      throw const FileSystemException('Selected status file is empty.');
    }

    final vaultDir = await getVaultDirectory();
    final id =
        '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(9999)}';
    final originalName = sourceFile.uri.pathSegments.last;
    if (originalName.isEmpty) {
      throw const FileSystemException('Selected status has no file name.');
    }
    final safeName = '${id}_$originalName';
    final destFile = File('${vaultDir.path}/$safeName');

    try {
      await sourceFile.copy(destFile.path);
      final stat = await destFile.stat();
      final newItem = VaultMediaItem(
        id: id,
        fileName: originalName,
        filePath: destFile.path,
        type: type,
        addedAt: DateTime.now(),
        sizeBytes: stat.size,
        sourceStatusId: sourceStatusId,
        source: source,
        statusDate: statusDate,
        isFavorite: isFavorite,
      );

      current.insert(0, newItem);
      await _saveIndex(current);
      return newItem;
    } catch (_) {
      await _deleteFileSafely(destFile);
      rethrow;
    }
  }

  Future<VaultMediaItem> restoreVaultItem(String id) async {
    final items = await _readVaultItems();
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw StateError('The selected item is not in the vault.');
    }

    final vaultItem = items[index];
    final vaultFile = File(vaultItem.filePath);
    if (!await vaultFile.exists()) {
      throw const FileSystemException('Vault file no longer exists.');
    }

    final supportDir = await _getSupportDirectory();
    final savedDir = Directory('${supportDir.path}/saved_status_media');
    await savedDir.create(recursive: true);

    final restoredName = '${vaultItem.id}_${vaultFile.uri.pathSegments.last}';
    var restoredFile = File('${savedDir.path}/$restoredName');
    if (await restoredFile.exists()) {
      restoredFile = File(
        '${savedDir.path}/${DateTime.now().microsecondsSinceEpoch}_$restoredName',
      );
    }
    late final FileStat restoredStat;
    try {
      await vaultFile.copy(restoredFile.path);
      restoredStat = await restoredFile.stat();
      if (restoredStat.size <= 0) {
        throw const FileSystemException('Restored status file is empty.');
      }
    } catch (_) {
      await _deleteFileSafely(restoredFile);
      rethrow;
    }

    final remaining = List<VaultMediaItem>.of(items)..removeAt(index);

    try {
      await _saveIndex(remaining);
    } catch (_) {
      await _deleteFileSafely(restoredFile);
      rethrow;
    }

    try {
      if (await vaultFile.exists()) {
        await vaultFile.delete();
      }
    } catch (error, stackTrace) {
      try {
        await _saveIndex(items);
      } catch (rollbackError, rollbackStackTrace) {
        debugPrint(
          'Could not restore vault index after file error: '
          '$rollbackError\n$rollbackStackTrace',
        );
      }
      await _deleteFileSafely(restoredFile);
      debugPrint('Could not remove restored vault file: $error\n$stackTrace');
      rethrow;
    }

    return vaultItem.copyWith(
      filePath: restoredFile.path,
      sizeBytes: restoredStat.size,
    );
  }

  Future<void> deleteVaultItem(String id) async {
    final current = await _readVaultItems();
    final target = current.where((item) => item.id == id).toList();
    for (final item in target) {
      final file = File(item.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
    current.removeWhere((item) => item.id == id);
    await _saveIndex(current);
  }

  Future<File> _indexFile() async {
    final dir = await getVaultDirectory();
    return File('${dir.path}/$_indexFileName');
  }

  Future<List<VaultMediaItem>> _readVaultItems() async {
    final file = await _indexFile();
    if (!await file.exists()) return [];
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Vault index must contain a list.');
    }

    final decodedItems = <VaultMediaItem>[];
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Vault index contains an invalid item.');
      }
      decodedItems.add(VaultMediaItem.fromJson(entry));
    }

    final items = <VaultMediaItem>[];
    for (final item in decodedItems) {
      if (!await _isInsideVault(item.filePath)) {
        throw const FormatException(
          'Vault index contains a file outside the vault folder.',
        );
      }
      if (await File(item.filePath).exists()) items.add(item);
    }
    if (items.length != decodedItems.length) {
      await _saveIndex(items);
    }
    return items;
  }

  Future<bool> _isInsideVault(String path) async {
    final vaultPath = (await getVaultDirectory()).absolute.path;
    final fileParent = File(path).parent.absolute.path;
    return Platform.isWindows
        ? vaultPath.toLowerCase() == fileParent.toLowerCase()
        : vaultPath == fileParent;
  }

  Future<Directory> _getSupportDirectory() async =>
      supportDirectory ?? await getApplicationSupportDirectory();

  Future<void> _deleteFileSafely(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (error, stackTrace) {
      debugPrint('Could not clean up file ${file.path}: $error\n$stackTrace');
    }
  }

  Future<void> _saveIndex(List<VaultMediaItem> items) async {
    final file = await _indexFile();
    final payload = jsonEncode(items.map((e) => e.toJson()).toList());
    await file.writeAsString(payload, flush: true);
  }

  Future<int> _readFailedAttempts() async {
    final raw = await _secureStorage.read(key: _keyFailedCount);
    return int.tryParse(raw ?? '0') ?? 0;
  }

  Future<DateTime?> _readLockoutUntil() async {
    final raw = await _secureStorage.read(key: _keyLockoutUntil);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> _resetAttemptState() async {
    await _secureStorage.delete(key: _keyFailedCount);
    await _secureStorage.delete(key: _keyLockoutUntil);
  }

  Uint8List _generateSalt(int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }

  Future<List<int>> _derivePinKey({
    required String pin,
    required Uint8List salt,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );
    final secretKey = SecretKey(utf8.encode(pin));
    final newKey = await pbkdf2.deriveKey(secretKey: secretKey, nonce: salt);
    return newKey.extractBytes();
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
