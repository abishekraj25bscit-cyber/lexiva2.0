/// Metadata model for an uploaded image or document in LEXIVA.
class UploadedFile {
  const UploadedFile({
    required this.id,
    required this.name,
    required this.type,
    required this.sizeBytes,
    required this.uploadedAt,
    this.url,
  });

  final String id;
  final String name;
  final String type; // 'image' or 'document'
  final int sizeBytes;
  final DateTime uploadedAt;
  final String? url;

  bool get isImage => type == 'image';

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'sizeBytes': sizeBytes,
        'uploadedAt': uploadedAt.toIso8601String(),
        'url': url,
      };

  factory UploadedFile.fromMap(Map<String, dynamic> map) => UploadedFile(
        id: (map['id'] ?? '') as String,
        name: (map['name'] ?? '') as String,
        type: (map['type'] ?? 'document') as String,
        sizeBytes: (map['sizeBytes'] ?? 0) as int,
        uploadedAt: DateTime.tryParse((map['uploadedAt'] ?? '') as String) ??
            DateTime.now(),
        url: map['url'] as String?,
      );
}
