import 'package:flutter/material.dart';
import '../models/status_item.dart';

class StatusProvider extends ChangeNotifier {
  final List<StatusItem> _allStatuses = [];

  void setSourceItems(StatusSource source, List<StatusItem> items) {
    final previous = {
      for (final item in _allStatuses.where((item) => item.source == source))
        item.id: item,
    };

    _allStatuses.removeWhere((item) => item.source == source);
    for (final item in items) {
      final old = previous[item.id];
      if (old != null) {
        item.isSaved = old.isSaved;
        item.isFavorite = old.isFavorite;
        item.isInVault = old.isInVault;
      }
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

  void saveSelectedStatuses() {
    for (var item in _allStatuses) {
      if (_selectedIds.contains(item.id)) {
        item.isSaved = true;
      }
    }
    _selectedIds.clear();
    notifyListeners();
  }

  void toggleSave(String id) {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    item.isSaved = !item.isSaved;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    item.isFavorite = !item.isFavorite;
    if (item.isFavorite) item.isSaved = true;
    notifyListeners();
  }

  void moveToVault(String id) {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    item.isInVault = true;
    item.isSaved = true;
    notifyListeners();
  }

  void removeFromVault(String id) {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    item.isInVault = false;
    notifyListeners();
  }

  void deleteSaved(String id) {
    final item = _allStatuses.firstWhere((e) => e.id == id);
    item.isSaved = false;
    item.isFavorite = false;
    item.isInVault = false;
    notifyListeners();
  }
}