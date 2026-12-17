import 'package:equatable/equatable.dart';
import 'picked_upload_file.dart';

/// Metadata record matching `public.analysis_files`.
class AnalysisFileModel extends Equatable {
  const AnalysisFileModel({
    required this.id,
    required this.analysisId,
    required this.storagePath,
    required this.fileName,
    this.mimeType,
    this.fileExtension,
    this.fileSize,
    this.createdAt,
  });

  final String id;
  final String analysisId;
  final String storagePath;
  final String fileName;
  final String? mimeType;
  final String? fileExtension;
  final int? fileSize;
  final DateTime? createdAt;

  bool get isImage =>
      isImageFile(mimeType: mimeType, extension: fileExtension);

  bool get isPdf =>
      mimeType?.toLowerCase() == 'application/pdf' ||
      fileExtension?.toLowerCase() == 'pdf';

  bool get isDicom =>
      mimeType?.toLowerCase() == 'application/dicom' ||
      fileExtension?.toLowerCase() == 'dcm' ||
      fileExtension?.toLowerCase() == 'dicom';

  String get formattedSize => formatFileSize(fileSize);

  factory AnalysisFileModel.fromJson(Map<String, dynamic> json) {
    return AnalysisFileModel(
      id: json['id'] as String? ?? '',
      analysisId: json['analysis_id'] as String? ?? '',
      storagePath: json['storage_path'] as String? ?? '',
      fileName: json['file_name'] as String? ?? 'file',
      mimeType: json['mime_type'] as String?,
      fileExtension: json['file_extension'] as String?,
      fileSize: (json['file_size'] as num?)?.toInt(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'analysis_id': analysisId,
      'storage_path': storagePath,
      'file_name': fileName,
      'mime_type': mimeType,
      'file_extension': fileExtension,
      'file_size': fileSize,
    };
  }

  @override
  List<Object?> get props => [
        id,
        analysisId,
        storagePath,
        fileName,
        mimeType,
        fileExtension,
        fileSize,
        createdAt,
      ];
}
