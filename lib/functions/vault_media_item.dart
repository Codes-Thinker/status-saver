enum VaultMediaType { image, video }

class VaultMediaItem {
  final String id;
  final String fileName;
  final String filePath;
  final VaultMediaType type;
  final DateTime addedAt;
  final int sizeBytes;

  const VaultMediaItem({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.type,
    required this.addedAt,
    required this.sizeBytes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'filePath': filePath,
    'type': type.name,
    'addedAt': addedAt.toIso8601String(),
    'sizeBytes': sizeBytes,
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
    );
  }
}
