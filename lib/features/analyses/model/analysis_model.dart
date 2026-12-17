import 'package:equatable/equatable.dart';
import 'analysis_file_model.dart';
import 'analysis_result_details.dart';
import 'analysis_status.dart';

/// Screening analysis record matching `public.analyses` joined with `analysis_files`.
class AnalysisModel extends Equatable {
  const AnalysisModel({
    required this.id,
    required this.userId,
    required this.status,
    this.result,
    this.aiModelVersion,
    this.errorMessage,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
    this.files = const [],
  });

  final String id;
  final String userId;
  final AnalysisStatus status;
  final Map<String, dynamic>? result;
  final String? aiModelVersion;
  final String? errorMessage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final List<AnalysisFileModel> files;

  AnalysisResultDetails get details => AnalysisResultDetails.fromJson(
        result,
        status: status,
        errorMessage: errorMessage,
      );

  DateTime get displayDate => completedAt ?? createdAt ?? DateTime.now();

  factory AnalysisModel.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    Map<String, dynamic>? parsedResult;
    if (rawResult is Map<String, dynamic>) {
      parsedResult = rawResult;
    } else if (rawResult is Map) {
      parsedResult = Map<String, dynamic>.from(rawResult);
    } else if (rawResult != null) {
      parsedResult = {'result': rawResult.toString()};
    }

    final rawFiles = json['analysis_files'];
    final parsedFiles = rawFiles is List
        ? rawFiles
            .whereType<Map>()
            .map((e) => AnalysisFileModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <AnalysisFileModel>[];

    return AnalysisModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      status: AnalysisStatus.fromString(json['status'] as String?),
      result: parsedResult,
      aiModelVersion: json['ai_model_version'] as String?,
      errorMessage: json['error_message'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'].toString())
          : null,
      files: parsedFiles,
    );
  }

  AnalysisModel copyWith({
    String? id,
    String? userId,
    AnalysisStatus? status,
    Map<String, dynamic>? result,
    String? aiModelVersion,
    String? errorMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    List<AnalysisFileModel>? files,
  }) {
    return AnalysisModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      result: result ?? this.result,
      aiModelVersion: aiModelVersion ?? this.aiModelVersion,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      files: files ?? this.files,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        status,
        result,
        aiModelVersion,
        errorMessage,
        createdAt,
        updatedAt,
        completedAt,
        files,
      ];
}
