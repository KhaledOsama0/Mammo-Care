import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_constants.dart';
import '../model/analysis_file_model.dart';
import '../model/analysis_model.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';
import '../service/ai_analysis_service.dart';
import '../service/http_ai_analysis_service.dart';

enum AnalysisSubmissionStage {
  analyzing,
  uploadingFiles,
  savingRecord,
}

/// Repository orchestrating AI screening and direct Supabase persistence
/// across `medical-files`, `public.analyses`, and `public.analysis_files`.
class AnalysisRepository {
  AnalysisRepository({
    SupabaseClient? client,
    AiAnalysisService? aiService,
    Uuid? uuid,
  })  : _client = client,
        _aiService = aiService ?? AiServiceFactory.create(),
        _uuid = uuid ?? const Uuid();

  final SupabaseClient? _client;
  final AiAnalysisService _aiService;
  final Uuid _uuid;

  SupabaseClient get client => _client ?? SupabaseConfig.client;

  String _requireUserId() {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Please sign in to access your analyses.');
    }
    return user.id;
  }

  /// Runs AI analysis first, then uploads files to `medical-files` and inserts
  /// the record into `public.analyses` + `public.analysis_files`.
  ///
  /// Cleans up uploaded Storage objects automatically if DB persistence fails.
  Future<AnalysisModel> submitAnalysis({
    required List<PickedUploadFile> files,
    void Function(AnalysisSubmissionStage stage)? onStageChanged,
  }) async {
    if (files.isEmpty) {
      throw ArgumentError('Select at least one file to analyze.');
    }

    final userId = _requireUserId();
    final analysisId = _uuid.v4();

    // 1. Run AI analysis (mock or real HTTP API)
    onStageChanged?.call(AnalysisSubmissionStage.analyzing);
    final aiResponse = await _aiService.analyzeFiles(files);

    // 2. Upload all files to private bucket `medical-files`
    onStageChanged?.call(AnalysisSubmissionStage.uploadingFiles);
    final uploadedPaths = <String>[];
    final fileInserts = <Map<String, dynamic>>[];

    try {
      for (final file in files) {
        final fileId = _uuid.v4();
        final safeName = _sanitizeStorageFileName(file.name);
        final rolePrefix =
            (file.viewRole != null && file.viewRole!.isNotEmpty)
                ? '${file.viewRole}_'
                : '';
        final storagePath = '$userId/$analysisId/${fileId}_$rolePrefix$safeName';

        await client.storage.from(AppConstants.medicalFilesBucket).uploadBinary(
              storagePath,
              file.bytes,
              fileOptions: FileOptions(
                contentType: file.mimeType ?? 'application/octet-stream',
                upsert: false,
              ),
            );

        uploadedPaths.add(storagePath);
        fileInserts.add({
          'id': fileId,
          'analysis_id': analysisId,
          'storage_path': storagePath,
          'file_name': file.name,
          'mime_type': file.mimeType,
          'file_extension': file.resolvedExtension.isEmpty
              ? null
              : file.resolvedExtension,
          'file_size': file.size,
        });
      }

      // 3. Persist analysis row & attached file metadata rows
      onStageChanged?.call(AnalysisSubmissionStage.savingRecord);
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final isTerminal = aiResponse.status != AnalysisStatus.pending;

      final insertedAnalysis = await client
          .from(AppConstants.analysesTable)
          .insert({
            'id': analysisId,
            'user_id': userId,
            'status': aiResponse.status.dbValue,
            'result': aiResponse.result,
            'ai_model_version': aiResponse.aiModelVersion,
            'error_message': aiResponse.errorMessage,
            'completed_at': isTerminal ? nowIso : null,
          })
          .select()
          .single();

      List<dynamic> insertedFiles = const [];
      try {
        insertedFiles = await client
            .from(AppConstants.analysisFilesTable)
            .insert(fileInserts)
            .select();
      } catch (e) {
        // Roll back the parent analysis row so no empty analysis stays behind.
        try {
          await client
              .from(AppConstants.analysesTable)
              .delete()
              .eq('id', analysisId);
        } catch (cleanupErr) {
          debugPrint('Analysis rollback failed: $cleanupErr');
        }
        rethrow;
      }

      final parsed = AnalysisModel.fromJson(
        Map<String, dynamic>.from(insertedAnalysis),
      );
      final fileModels = insertedFiles
          .whereType<Map>()
          .map((e) => AnalysisFileModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      return parsed.copyWith(files: fileModels);
    } catch (e) {
      if (uploadedPaths.isNotEmpty) {
        try {
          await client.storage
              .from(AppConstants.medicalFilesBucket)
              .remove(uploadedPaths);
        } catch (cleanupErr) {
          debugPrint('Storage rollback cleanup failed: $cleanupErr');
        }
      }
      rethrow;
    }
  }

  /// Fetches all analyses belonging to the current patient, newest first.
  Future<List<AnalysisModel>> getMyAnalyses() async {
    _requireUserId();
    final rows = await client
        .from(AppConstants.analysesTable)
        .select('*, ${AppConstants.analysisFilesTable}(*)')
        .order('created_at', ascending: false);

    return (rows as List)
        .whereType<Map>()
        .map((row) => AnalysisModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  /// Fetches a single analysis with its attached files (useful on Web refreshes).
  Future<AnalysisModel?> getAnalysisById(String analysisId) async {
    _requireUserId();
    final row = await client
        .from(AppConstants.analysesTable)
        .select('*, ${AppConstants.analysisFilesTable}(*)')
        .eq('id', analysisId)
        .maybeSingle();

    if (row == null) return null;
    return AnalysisModel.fromJson(Map<String, dynamic>.from(row));
  }

  /// Deletes an analysis record (`ON DELETE CASCADE` deletes `analysis_files`)
  /// and cleans up its private Storage objects.
  Future<void> deleteAnalysis(AnalysisModel analysis) async {
    _requireUserId();

    final paths = analysis.files
        .map((f) => f.storagePath)
        .where((p) => p.trim().isNotEmpty)
        .toList();

    if (paths.isNotEmpty) {
      try {
        await client.storage.from(AppConstants.medicalFilesBucket).remove(paths);
      } catch (e) {
        debugPrint('Storage object deletion warning: $e');
      }
    }

    await client
        .from(AppConstants.analysesTable)
        .delete()
        .eq('id', analysis.id);
  }

  /// Creates a temporary signed download/preview URL for a private file.
  Future<String> createSignedFileUrl(String storagePath) async {
    _requireUserId();
    return client.storage
        .from(AppConstants.medicalFilesBucket)
        .createSignedUrl(storagePath, AppConstants.signedUrlExpirySeconds);
  }

  static String _sanitizeStorageFileName(String rawName) {
    final trimmed = rawName.trim();
    final sanitized = trimmed
        .replaceAll(RegExp(r'[^a-zA-Z0-9._\-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    if (sanitized.isEmpty || sanitized == '.' || sanitized == '..') {
      return 'medical_file';
    }
    return sanitized;
  }
}
