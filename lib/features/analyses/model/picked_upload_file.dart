import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';

const Set<String> _imageExtensions = {
  'jpg',
  'jpeg',
  'png',
  'webp',
  'gif',
  'bmp',
};

/// Formats a byte count into a human-readable file size string.
String formatFileSize(int? bytes) {
  if (bytes == null || bytes < 0) return '—';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Checks whether a file is an image using its MIME type or extension.
bool isImageFile({String? mimeType, String? extension}) {
  if (mimeType != null && mimeType.toLowerCase().startsWith('image/')) {
    return true;
  }
  if (extension != null &&
      _imageExtensions.contains(extension.toLowerCase())) {
    return true;
  }
  return false;
}

/// Cross-platform representation of a picked medical file ready for AI analysis
/// and binary upload to Supabase Storage.
class PickedUploadFile extends Equatable {
  const PickedUploadFile({
    required this.name,
    required this.bytes,
    required this.size,
    this.extension,
    this.mimeType,
    this.viewRole,
  });

  final String name;
  final Uint8List bytes;
  final int size;
  final String? extension;
  final String? mimeType;

  /// Optional view tag (`'cc'`, `'mlo'`, or `null` for extra attachments).
  final String? viewRole;

  bool get isImage => isImageFile(mimeType: mimeType, extension: extension);

  bool get isPdf =>
      mimeType?.toLowerCase() == 'application/pdf' ||
      extension?.toLowerCase() == 'pdf';

  bool get isDicom =>
      mimeType?.toLowerCase() == 'application/dicom' ||
      extension?.toLowerCase() == 'dcm' ||
      extension?.toLowerCase() == 'dicom';

  String get formattedSize => formatFileSize(size);

  String get resolvedExtension {
    if (extension != null && extension!.trim().isNotEmpty) {
      return extension!.trim().toLowerCase();
    }
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      return name.substring(dotIndex + 1).toLowerCase();
    }
    return '';
  }

  PickedUploadFile copyWith({String? viewRole}) {
    return PickedUploadFile(
      name: name,
      bytes: bytes,
      size: size,
      extension: extension,
      mimeType: mimeType,
      viewRole: viewRole ?? this.viewRole,
    );
  }

  /// Reads bytes safely on both Flutter Web and native Mobile/Desktop.
  static Future<PickedUploadFile> fromPlatformFile(
    PlatformFile file, {
    String? viewRole,
  }) async {
    final bytes = await file.readAsBytes();
    final size = file.lengthSync() ?? bytes.length;
    final ext = file.extension?.trim().toLowerCase();
    final headerBytes = bytes.length > 32 ? bytes.sublist(0, 32) : bytes;
    final detectedMime = lookupMimeType(file.name, headerBytes: headerBytes) ??
        file.xFile.mimeType ??
        (ext == 'dcm' || ext == 'dicom'
            ? 'application/dicom'
            : 'application/octet-stream');

    return PickedUploadFile(
      name: file.name,
      bytes: bytes,
      size: size,
      extension: ext,
      mimeType: detectedMime,
      viewRole: viewRole,
    );
  }

  @override
  List<Object?> get props => [name, size, extension, mimeType, viewRole];
}
