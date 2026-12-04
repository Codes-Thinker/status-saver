import 'dart:convert';

import 'package:watsapp_status_sever/models/status_item.dart';

enum AutoSaveDestination { gallery, privateFolder }

enum AutoSaveMediaType { photos, videos, both }

class AutoSaveSettings {
  final bool autoSaveEnabled;
  final AutoSaveDestination saveDestination;
  final AutoSaveMediaType autoSaveMediaType;

  const AutoSaveSettings({
    this.autoSaveEnabled = false,
    this.saveDestination = AutoSaveDestination.gallery,
    this.autoSaveMediaType = AutoSaveMediaType.both,
  });

  AutoSaveSettings copyWith({
    bool? autoSaveEnabled,
    AutoSaveDestination? saveDestination,
    AutoSaveMediaType? autoSaveMediaType,
  }) {
    return AutoSaveSettings(
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
      saveDestination: saveDestination ?? this.saveDestination,
      autoSaveMediaType: autoSaveMediaType ?? this.autoSaveMediaType,
    );
  }

  bool includes(MediaType type) {
    switch (autoSaveMediaType) {
      case AutoSaveMediaType.photos:
        return type == MediaType.photo;
      case AutoSaveMediaType.videos:
        return type == MediaType.video;
      case AutoSaveMediaType.both:
        return true;
    }
  }

  Map<String, Object> toJson() => {
    'autoSaveEnabled': autoSaveEnabled,
    'saveDestination': saveDestination.name,
    'autoSaveMediaType': autoSaveMediaType.name,
  };

  String encode() => jsonEncode(toJson());

  factory AutoSaveSettings.decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Auto-save settings must contain an object.');
    }

    final enabled = decoded['autoSaveEnabled'];
    if (enabled is! bool) {
      throw const FormatException('Auto-save enabled setting is invalid.');
    }

    return AutoSaveSettings(
      autoSaveEnabled: enabled,
      saveDestination: _enumValue(
        AutoSaveDestination.values,
        decoded['saveDestination'],
        'destination',
      ),
      autoSaveMediaType: _enumValue(
        AutoSaveMediaType.values,
        decoded['autoSaveMediaType'],
        'media type',
      ),
    );
  }

  static T _enumValue<T extends Enum>(
    List<T> values,
    Object? rawValue,
    String label,
  ) {
    for (final value in values) {
      if (value.name == rawValue) return value;
    }
    throw FormatException('Auto-save $label setting is invalid.');
  }
}
