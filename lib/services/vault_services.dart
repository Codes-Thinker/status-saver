import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:watsapp_status_sever/functions/vault_media_item.dart';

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

  VaultService({FlutterSecureStorage? secureStorage, Random? random})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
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
    final baseDir = await getApplicationSupportDirectory();
    final vaultDir = Directory('${baseDir.path}/$_vaultFolderName');
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }
    return vaultDir;
  }

  Future<List<VaultMediaItem>> loadVaultItems() async {
    try {
      final file = await _indexFile();
      if (!await file.exists()) return [];
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = decoded
          .map((e) => VaultMediaItem.fromJson(e as Map<String, dynamic>))
          .where((item) => File(item.filePath).existsSync())
          .toList();
      if (items.length != decoded.length) {
        await _saveIndex(items);
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<VaultMediaItem> moveFileToVault({
    required File sourceFile,
    required VaultMediaType type,
  }) async {
    if (!await sourceFile.exists()) {
      throw const FileSystemException('Selected file does not exist.');
    }

    final vaultDir = await getVaultDirectory();
    final id =
        '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(9999)}';
    final originalName = sourceFile.uri.pathSegments.last;
    final safeName = '${id}_$originalName';
    final destFile = File('${vaultDir.path}/$safeName');

    await sourceFile.copy(destFile.path);
    if (await sourceFile.exists()) {
      try {
        await sourceFile.delete();
      } catch (_) {}
    }

    final stat = await destFile.stat();
    final newItem = VaultMediaItem(
      id: id,
      fileName: originalName,
      filePath: destFile.path,
      type: type,
      addedAt: DateTime.now(),
      sizeBytes: stat.size,
    );

    final current = await loadVaultItems();
    current.insert(0, newItem);
    await _saveIndex(current);
    return newItem;
  }

  Future<void> deleteVaultItem(String id) async {
    final current = await loadVaultItems();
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
