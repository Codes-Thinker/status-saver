import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:watsapp_status_sever/models/status_item.dart';

class SavedStatusService {
  static const String _directoryName = 'saved_status_media';
  static const String _indexFileName = 'saved_status_index.json';

  final Directory? supportDirectory;

  SavedStatusService({this.supportDirectory});

  Future<List<StatusItem>> loadSavedStatuses() async {
    final storedItems = await _readIndex();
    final availableItems = <StatusItem>[];

    for (final item in storedItems) {
      if (!item.isSaved && !item.isFavorite) continue;
      final file = File(item.path);
      if (await _isInsideSavedDirectory(file) && await file.exists()) {
        availableItems.add(item);
      }
    }

    if (availableItems.length != storedItems.length) {
      await _writeIndex(availableItems);
    }
    return availableItems;
  }

  Future<StatusItem?> saveStatus(
    StatusItem item, {
    required bool isSaved,
    required bool isFavorite,
  }) async {
    final currentItems = await _readIndex();
    final previousItems = currentItems
        .where((stored) => stored.id == item.id)
        .toList();
    final previous = previousItems.isEmpty ? null : previousItems.first;
    currentItems.removeWhere((stored) => stored.id == item.id);

    if (!isSaved && !isFavorite) {
      await _writeIndex(currentItems);
      if (previous != null) await _deleteFileSafely(File(previous.path));
      return null;
    }

    final directory = await _getSavedDirectory();
    await directory.create(recursive: true);

    File? storedFile;
    for (final candidatePath in [previous?.path, item.path]) {
      if (candidatePath == null) continue;
      final candidate = File(candidatePath);
      if (await candidate.exists() &&
          await _isInsideSavedDirectory(candidate)) {
        storedFile = candidate;
        break;
      }
    }

    var createdCopy = false;
    if (storedFile == null) {
      final sourceFile = File(item.path);
      if (!await sourceFile.exists() || await sourceFile.length() == 0) {
        throw const FileSystemException(
          'The status file is no longer available.',
        );
      }

      final target = await _fileForStatus(directory, item);
      storedFile = await sourceFile.copy(target.path);
      createdCopy = true;
    }

    try {
      final stat = await storedFile.stat();
      final savedItem = StatusItem(
        id: item.id,
        fileName: item.fileName,
        path: storedFile.path,
        sourcePath: item.sourcePath,
        type: item.type,
        source: item.source,
        date: item.date,
        size: '${stat.size} B',
        duration: item.duration,
        isSaved: isSaved,
        isFavorite: isFavorite,
      );
      currentItems.add(savedItem);
      await _writeIndex(currentItems);
      return savedItem;
    } catch (_) {
      if (createdCopy) await _deleteFileSafely(storedFile);
      rethrow;
    }
  }

  Future<void> removeStatus(String id) async {
    final currentItems = await _readIndex();
    final removed = currentItems.where((item) => item.id == id).toList();
    if (removed.isEmpty) return;

    currentItems.removeWhere((item) => item.id == id);
    await _writeIndex(currentItems);
    for (final item in removed) {
      await _deleteFileSafely(File(item.path));
    }
  }

  Future<void> clearSavedStatuses() async {
    final currentItems = await _readIndex();
    final retainedItems = <StatusItem>[];

    for (final item in currentItems) {
      if (item.isFavorite) {
        retainedItems.add(
          _copyWithFlags(item, isSaved: false, isFavorite: true),
        );
      }
    }

    await _writeIndex(retainedItems);
    await _deleteUnreferencedFiles(retainedItems);
  }

  Future<Directory> _getSavedDirectory() async {
    final support = supportDirectory ?? await getApplicationSupportDirectory();
    return Directory('${support.path}/$_directoryName');
  }

  Future<File> _indexFile() async {
    final directory = await _getSavedDirectory();
    return File('${directory.path}/$_indexFileName');
  }

  Future<File> _fileForStatus(Directory directory, StatusItem item) async {
    final digest = await Sha256().hash(utf8.encode(item.id));
    final key = digest.bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    final extension = _fileExtension(item.fileName);
    return File('${directory.path}/$key$extension');
  }

  String _fileExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex < 0) return '.media';

    final extension = fileName.substring(dotIndex).toLowerCase();
    return RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(extension)
        ? extension
        : '.media';
  }

  Future<List<StatusItem>> _readIndex() async {
    final file = await _indexFile();
    if (!await file.exists()) return [];

    final contents = await file.readAsString();
    if (contents.trim().isEmpty) return [];
    final decoded = jsonDecode(contents);
    if (decoded is! List) {
      throw const FormatException('Saved status index must contain a list.');
    }

    return decoded.map((entry) {
      if (entry is! Map) {
        throw const FormatException('Saved status index has an invalid entry.');
      }
      return _statusFromJson(Map<String, dynamic>.from(entry));
    }).toList();
  }

  StatusItem _statusFromJson(Map<String, dynamic> json) {
    final type = MediaType.values.where((value) => value.name == json['type']);
    final source = StatusSource.values.where(
      (value) => value.name == json['source'],
    );
    if (type.isEmpty || source.isEmpty) {
      throw const FormatException('Saved status metadata is invalid.');
    }

    return StatusItem(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      path: json['path'] as String,
      sourcePath: json['sourcePath'] as String? ?? json['id'] as String,
      type: type.first,
      source: source.first,
      date: json['date'] as String,
      size: json['size'] as String,
      duration: json['duration'] as String?,
      isSaved: json['isSaved'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _statusToJson(StatusItem item) => {
    'id': item.id,
    'fileName': item.fileName,
    'path': item.path,
    'sourcePath': item.sourcePath,
    'type': item.type.name,
    'source': item.source.name,
    'date': item.date,
    'size': item.size,
    'duration': item.duration,
    'isSaved': item.isSaved,
    'isFavorite': item.isFavorite,
  };

  StatusItem _copyWithFlags(
    StatusItem item, {
    required bool isSaved,
    required bool isFavorite,
  }) {
    return StatusItem(
      id: item.id,
      fileName: item.fileName,
      path: item.path,
      sourcePath: item.sourcePath,
      type: item.type,
      source: item.source,
      date: item.date,
      size: item.size,
      duration: item.duration,
      isSaved: isSaved,
      isFavorite: isFavorite,
    );
  }

  Future<void> _writeIndex(List<StatusItem> items) async {
    final file = await _indexFile();
    if (items.isEmpty) {
      if (await file.exists()) await file.delete();
      return;
    }
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode(items.map(_statusToJson).toList()),
      flush: true,
    );
  }

  Future<bool> _isInsideSavedDirectory(File file) async {
    if (!await file.exists()) return false;
    final fileType = await FileSystemEntity.type(file.path, followLinks: false);
    if (fileType != FileSystemEntityType.file) return false;

    final resolvedFilePath = await file.resolveSymbolicLinks();
    final resolvedDirectoryPath = await (await _getSavedDirectory())
        .resolveSymbolicLinks();
    final fileParent = File(resolvedFilePath).parent.path;
    return Platform.isWindows
        ? fileParent.toLowerCase() == resolvedDirectoryPath.toLowerCase()
        : fileParent == resolvedDirectoryPath;
  }

  Future<void> _deleteFileSafely(File file) async {
    try {
      if (await _isInsideSavedDirectory(file)) {
        await file.delete();
      }
    } catch (error, stackTrace) {
      debugPrint('Could not remove saved media file: $error\n$stackTrace');
      rethrow;
    }
  }

  Future<void> _deleteUnreferencedFiles(List<StatusItem> retained) async {
    final directory = await _getSavedDirectory();
    if (!await directory.exists()) return;
    final retainedPaths = retained.map((item) => _pathKey(item.path)).toSet();
    final indexPath = (await _indexFile()).path;

    await for (final entry in directory.list(followLinks: false)) {
      if (_pathKey(entry.path) == _pathKey(indexPath)) continue;
      final type = await FileSystemEntity.type(entry.path, followLinks: false);
      if (type == FileSystemEntityType.file &&
          retainedPaths.contains(_pathKey(entry.path))) {
        continue;
      }
      if (type == FileSystemEntityType.link) {
        await entry.delete();
      } else {
        await entry.delete(recursive: true);
      }
    }
  }

  String _pathKey(String path) {
    final absolutePath = File(path).absolute.path;
    return Platform.isWindows
        ? absolutePath.replaceAll('/', r'\').toLowerCase()
        : absolutePath;
  }
}
