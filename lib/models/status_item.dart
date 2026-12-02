enum MediaType { photo, video }

enum StatusSource { whatsapp, whatsappBusiness }

class StatusItem {
  final String id;
  final String fileName;
  String path;
  final String sourcePath;
  final MediaType type;
  final StatusSource source;
  final String date;
  final String size;
  final String? duration; // Videos ke liye (e.g., "0:15")
  bool isSaved;
  bool isFavorite;
  bool isInVault;

  StatusItem({
    required this.id,
    required this.fileName,
    required this.path,
    String? sourcePath,
    required this.type,
    required this.source,
    required this.date,
    required this.size,
    this.duration,
    this.isSaved = false,
    this.isFavorite = false,
    this.isInVault = false,
  }) : sourcePath = sourcePath ?? path;
}
