import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/services/auto_save_service.dart';
import 'package:watsapp_status_sever/services/app_storage_service.dart';
import 'package:watsapp_status_sever/services/saved_status_service.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';

class SaveStatusesResult {
  final int savedCount;
  final int galleryFailures;
  final int saveFailures;

  const SaveStatusesResult({
    required this.savedCount,
    required this.galleryFailures,
    required this.saveFailures,
  });
}

class StatusProvider extends ChangeNotifier {
  final VaultService _vaultService;
  final AutoSaveService _autoSaveService;
  final AppStorageService _appStorageService;
  final SavedStatusService _savedStatusService;
  final StatusExportService _statusExportService;
  final List<StatusItem> _allStatuses = [];
  Future<void>? _initialization;
  String? initializationError;

  StatusProvider({
    VaultService? vaultService,
    AutoSaveService? autoSaveService,
    AppStorageService? appStorageService,
    SavedStatusService? savedStatusService,
    StatusExportService? statusExportService,
  }) : _vaultService = vaultService ?? VaultService(),
       _autoSaveService = autoSaveService ?? AutoSaveService(),
       _appStorageService = appStorageService ?? AppStorageService(),
       _savedStatusService = savedStatusService ?? SavedStatusService(),
       _statusExportService = statusExportService ?? StatusExportService();

  Future<void> initialize() {
    return _initialization ??= _loadSavedStatuses();
  }

  Future<AutoSaveRunResult> autoSaveStatuses(List<StatusItem> statuses) {
    return _autoSaveService.saveStatuses(statuses);
  }

  Future<void> autoSaveStatusesOnAppOpen() async {
    try {
      await _autoSaveService.saveStatusesOnAppOpen();
    } catch (error, stackTrace) {
      debugPrint('Could not run auto-save on app open: $error\n$stackTrace');
    }
  }

  Future<void> _loadSavedStatuses() async {
    try {
      final savedStatuses = await _savedStatusService.loadSavedStatuses();
      for (final item in savedStatuses) {
        _allStatuses.removeWhere((existing) => existing.id == item.id);
        _allStatuses.add(item);
      }
    } catch (error, stackTrace) {
      initializationError = 'Could not load saved statuses.';
      debugPrint('Could not load saved statuses: $error\n$stackTrace');
    }
    notifyListeners();
  }

  Future<void> refreshSavedStatuses() async {
    await initialize();
    final savedStatuses = await _savedStatusService.loadSavedStatuses();
    for (final item in savedStatuses) {
      _allStatuses.removeWhere((existing) => existing.id == item.id);
      _allStatuses.add(item);
    }
    notifyListeners();
  }

  void setSourceItems(StatusSource source, List<StatusItem> items) {
    final incomingIds = items.map((item) => item.id).toSet();
    final previous = {
      for (final item in _allStatuses.where(
        (item) => item.source == source && incomingIds.contains(item.id),
      ))
        item.id: item,
    };

    _allStatuses.removeWhere(
      (item) =>
          item.source == source &&
          !incomingIds.contains(item.id) &&
          !item.isSaved &&
          !item.isFavorite &&
          !item.isInVault,
    );
    for (final item in items) {
      final old = previous[item.id];
      if (old != null) {
        item.isSaved = old.isSaved;
        item.isFavorite = old.isFavorite;
        item.isInVault = old.isInVault;
        if (old.isSaved || old.isFavorite) item.path = old.path;
      }
      _allStatuses.removeWhere((existing) => existing.id == item.id);
      _allStatuses.add(item);
    }

    _selectedIds.removeWhere(
      (id) => !_allStatuses.any((item) => item.id == id),
    );
    notifyListeners();
  }

  // Multi-select state
  final Set<String> _selectedIds = {};
  Set<String> get selectedIds => _selectedIds;
  bool get isSelectionMode => _selectedIds.isNotEmpty;

  List<StatusItem> getBySource(StatusSource source, MediaType type) {
    return _allStatuses
        .where((item) => item.source == source && item.type == type)
        .toList();
  }

  List<StatusItem> getSavedByType(MediaType type) {
    return _allStatuses
        .where((item) => item.isSaved && !item.isInVault && item.type == type)
        .toList();
  }

  List<StatusItem> get favoriteStatuses =>
      _allStatuses.where((item) => item.isFavorite && !item.isInVault).toList();

  List<StatusItem> get vaultStatuses =>
      _allStatuses.where((item) => item.isInVault).toList();

  void toggleSelection(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  Future<SaveStatusesResult> saveSelectedStatuses() async {
    final selectedStatuses = _allStatuses
        .where((item) => _selectedIds.contains(item.id))
        .toList();
    final autoSaveEnabled = await _appStorageService.getAutoSaveEnabled();
    var gallerySaveFailures = 0;
    var saveFailures = 0;
    var savedCount = 0;

    for (final item in selectedStatuses) {
      try {
        final savedItem = await _savedStatusService.saveStatus(
          item,
          isSaved: true,
          isFavorite: item.isFavorite,
        );
        if (savedItem == null) continue;
        _applySavedItem(item, savedItem);
        savedCount++;

        if (autoSaveEnabled) {
          final result = await _statusExportService.saveStatus(item);
          if (!result.ok) gallerySaveFailures++;
        }
      } catch (error, stackTrace) {
        saveFailures++;
        debugPrint('Could not save ${item.fileName}: $error\n$stackTrace');
      }
    }

    _selectedIds.clear();
    notifyListeners();
    return SaveStatusesResult(
      savedCount: savedCount,
      galleryFailures: gallerySaveFailures,
      saveFailures: saveFailures,
    );
  }

  Future<StatusExportResult> saveStatus(String id) async {
    final item = _allStatuses.firstWhere((status) => status.id == id);
    try {
      final savedItem = await _savedStatusService.saveStatus(
        item,
        isSaved: true,
        isFavorite: item.isFavorite,
      );
      if (savedItem == null) {
        throw StateError('Saved status was not returned by storage.');
      }
      _applySavedItem(item, savedItem);
      notifyListeners();

      try {
        await _statusExportService.saveStatus(item);
      } catch (error, stackTrace) {
        debugPrint(
          'Could not export saved status to Gallery: $error\n$stackTrace',
        );
      }
      return const StatusExportResult(
        ok: true,
        message: 'Saved to Saved Media',
      );
    } catch (error, stackTrace) {
      debugPrint('Could not save status: $error\n$stackTrace');
      return const StatusExportResult(
        ok: false,
        message: 'Could not save this status.',
      );
    }
  }

  Future<bool> toggleFavorite(String id) async {
    final item = _allStatuses.firstWhere((status) => status.id == id);
    final isFavorite = !item.isFavorite;
    final savedItem = await _savedStatusService.saveStatus(
      item,
      isSaved: item.isSaved,
      isFavorite: isFavorite,
    );
    if (savedItem != null) {
      _applySavedItem(item, savedItem);
    } else {
      item.isFavorite = false;
      item.path = item.sourcePath;
    }
    notifyListeners();
    return item.isFavorite;
  }

  Future<void> moveToVault(String id) async {
    final item = _allStatuses.firstWhere((status) => status.id == id);
    await _vaultService.addStatusToVault(item);
    await _savedStatusService.removeStatus(item.id);
    item.isInVault = true;
    item.isSaved = true;
    item.path = item.sourcePath;
    notifyListeners();
  }

  Future<void> clearSavedStatuses() async {
    await _savedStatusService.clearSavedStatuses();
    for (final item in _allStatuses) {
      if (!item.isInVault && item.isSaved) {
        item.isSaved = false;
        if (!item.isFavorite) item.path = item.sourcePath;
      }
    }
    _selectedIds.clear();
    notifyListeners();
  }

  void removeFromVault(String id) {
    final item = _allStatuses.firstWhere((status) => status.id == id);
    item.isInVault = false;
    notifyListeners();
  }

  Future<StatusExportResult?> restoreFromVault(StatusItem item) async {
    final index = _allStatuses.indexWhere((status) => status.id == item.id);
    if (index >= 0) item.isFavorite = _allStatuses[index].isFavorite;

    final savedItem = await _savedStatusService.saveStatus(
      item,
      isSaved: true,
      isFavorite: item.isFavorite,
    );
    if (savedItem != null) _applySavedItem(item, savedItem);
    item.isInVault = false;

    if (index < 0) {
      _allStatuses.add(item);
    } else {
      _allStatuses[index] = item;
    }
    notifyListeners();

    try {
      if (!await _appStorageService.getAutoSaveEnabled()) return null;
      return await _statusExportService.saveStatus(item);
    } catch (error, stackTrace) {
      debugPrint('Could not auto-save restored media: $error\n$stackTrace');
      return const StatusExportResult(
        ok: false,
        message: 'Could not save restored media to Gallery.',
      );
    }
  }

  Future<void> deleteSaved(String id) async {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    await _savedStatusService.saveStatus(
      item,
      isSaved: false,
      isFavorite: false,
    );
    item.isSaved = false;
    item.isFavorite = false;
    item.isInVault = false;
    item.path = item.sourcePath;
    notifyListeners();
  }

  void _applySavedItem(StatusItem target, StatusItem saved) {
    target.path = saved.path;
    target.isSaved = saved.isSaved;
    target.isSaved = saved.isSaved;
    target.isFavorite = saved.isFavorite;
    target.isInVault = false;
  }
}
