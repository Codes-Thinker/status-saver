enum MediaType { photo, video }

enum StatusSource { whatsapp, whatsappBusiness }

class StatusItem {
  final String id;
  final String fileName;
  final String path; // Baad mein real storage path ya network URL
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
    required this.type,
    required this.source,
    required this.date,
    required this.size,
    this.duration,
    this.isSaved = false,
    this.isFavorite = false,
    this.isInVault = false,
  });
}
