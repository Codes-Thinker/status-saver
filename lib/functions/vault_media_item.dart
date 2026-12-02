import 'package:watsapp_status_sever/models/status_item.dart';

enum VaultMediaType { image, video }

class VaultMediaItem {
  final String id;
  final String fileName;
  final String filePath;
  final VaultMediaType type;
  final DateTime addedAt;
  final int sizeBytes;
  final String? sourceStatusId;
  final StatusSource? source;
  final String? statusDate;
  final bool isFavorite;

  const VaultMediaItem({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.type,
    required this.addedAt,
    required this.sizeBytes,
    this.sourceStatusId,
    this.source,
    this.statusDate,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'filePath': filePath,
    'type': type.name,
    'addedAt': addedAt.toIso8601String(),
    'sizeBytes': sizeBytes,
    'sourceStatusId': sourceStatusId,
    'source': source?.name,
    'statusDate': statusDate,
    'isFavorite': isFavorite,
  };

  factory VaultMediaItem.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? 'image';
    return VaultMediaItem(
      id: json['id'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'media',
      filePath: json['filePath'] as String? ?? '',
      type: rawType == 'video' ? VaultMediaType.video : VaultMediaType.image,
      addedAt:
          DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
      sizeBytes: json['sizeBytes'] as int? ?? 0,
      sourceStatusId: json['sourceStatusId'] as String?,
      source: _parseSource(json['source'] as String?),
      statusDate: json['statusDate'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  VaultMediaItem copyWith({String? filePath, int? sizeBytes}) {
    return VaultMediaItem(
      id: id,
      fileName: fileName,
      filePath: filePath ?? this.filePath,
      type: type,
      addedAt: addedAt,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sourceStatusId: sourceStatusId,
      source: source,
      statusDate: statusDate,
      isFavorite: isFavorite,
    );
  }

  static StatusSource? _parseSource(String? rawSource) {
    for (final source in StatusSource.values) {
      if (source.name == rawSource) return source;
    }
    return null;
  }
}
