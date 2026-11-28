/// An uploaded report (`ReportOut` in backend/schemas.py, FR-07).
class Report {
  final int id;
  final String title;

  /// 'jpg', 'png' or 'pdf', decided by the server from the file's content.
  final String fileType;
  final int fileSizeBytes;

  /// Who uploaded it: the patient, a caregiver, ... (FR-08).
  final String uploadedByName;
  final DateTime uploadedAt;

  const Report({
    required this.id,
    required this.title,
    required this.fileType,
    required this.fileSizeBytes,
    required this.uploadedByName,
    required this.uploadedAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as int,
      title: json['title'] as String,
      fileType: json['file_type'] as String,
      fileSizeBytes: json['file_size_bytes'] as int,
      uploadedByName: json['uploaded_by_name'] as String,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    );
  }

  bool get isPdf => fileType == 'pdf';

  /// "850 KB" or "2.3 MB".
  String get sizeLabel => fileSizeBytes < 1024 * 1024
      ? '${(fileSizeBytes / 1024).ceil()} KB'
      : '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
