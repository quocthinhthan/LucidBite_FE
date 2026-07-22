class HistoryEntry {
  const HistoryEntry({
    required this.sessionId,
    required this.name,
    required this.status,
    required this.createdAt,
    required this.scanMethod,
    this.barcode,
    this.brand,
    this.score,
  });

  final String sessionId;
  final String name;
  final String status;
  final DateTime? createdAt;
  final String scanMethod;
  final String? barcode;
  final String? brand;
  final num? score;
}

class HistoryImage {
  const HistoryImage({
    required this.id,
    required this.imageType,
    required this.createdAt,
    this.mimeType,
  });

  final String id;
  final String imageType;
  final DateTime? createdAt;
  final String? mimeType;
}

class HistoryDetail {
  const HistoryDetail({
    required this.entry,
    required this.images,
    required this.startedAt,
    this.completedAt,
    this.updatedAt,
    this.errorCode,
    this.appVersion,
  });

  final HistoryEntry entry;
  final List<HistoryImage> images;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? updatedAt;
  final String? errorCode;
  final String? appVersion;
}
