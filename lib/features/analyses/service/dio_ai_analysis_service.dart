import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/constants/app_constants.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';
import 'ai_analysis_service.dart';

/// Dio client connecting directly to the FastAPI `POST /predict` endpoint
/// (`cc_image` and `mlo_image` multipart fields).
class DioAiAnalysisService implements AiAnalysisService {
  DioAiAnalysisService({
    required this.baseUrl,
    this.endpoint = '/predict',
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                sendTimeout: kIsWeb ? null : const Duration(seconds: 120),
                receiveTimeout: const Duration(seconds: 90),
                headers: const {
                  'ngrok-skip-browser-warning': 'true',
                  'Accept': 'application/json',
                },
              ),
            );

  final String baseUrl;
  final String endpoint;
  final Dio _dio;

  @override
  Future<AiAnalysisResponse> analyzeFiles(List<PickedUploadFile> files) async {
    final trimmedBase = baseUrl.trim();
    if (trimmedBase.isEmpty) {
      throw StateError(
        'AI_API_URL is not configured. Pass --dart-define-from-file=.env.json.',
      );
    }

    final (:ccFile, :mloFile) = _resolveCcAndMlo(files);

    final normalizedBase = trimmedBase.endsWith('/')
        ? trimmedBase.substring(0, trimmedBase.length - 1)
        : trimmedBase;
    final normalizedPath = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final url = '$normalizedBase$normalizedPath';

    final formData = FormData.fromMap({
      'cc_image': MultipartFile.fromBytes(
        ccFile.bytes,
        filename: ccFile.name,
        contentType: _parseMediaType(ccFile),
      ),
      'mlo_image': MultipartFile.fromBytes(
        mloFile.bytes,
        filename: mloFile.name,
        contentType: _parseMediaType(mloFile),
      ),
    });

    late final Response<dynamic> response;
    try {
      response = await _dio
          .post<dynamic>(
            url,
            data: formData,
            options: Options(
              headers: const {
                'ngrok-skip-browser-warning': 'true',
                'Accept': 'application/json',
              },
            ),
          )
          .timeout(const Duration(seconds: 95));
    } on TimeoutException {
      throw Exception('AI server request timed out. Please try again.');
    } on DioException catch (e) {
      throw _mapDioException(e);
    }

    final map = _normalizeBodyMap(response.data);
    final statusCode = response.statusCode ?? 200;
    if (statusCode < 200 || statusCode >= 300) {
      final detailMsg = _extractErrorDetail(map);
      throw Exception(detailMsg ?? 'AI API returned HTTP $statusCode.');
    }

    final modelVersion = (map['model'] ??
            map['model_version'] ??
            map['ai_model_version'])
        ?.toString()
        .trim();

    if (map['success'] == false) {
      final errMsg = map['error']?.toString() ??
          map['reason']?.toString() ??
          map['message']?.toString() ??
          'AI prediction failed.';
      return AiAnalysisResponse(
        status: AnalysisStatus.failed,
        result: map,
        aiModelVersion: modelVersion,
        errorMessage: errMsg,
      );
    }

    final rawStatus = map['status']?.toString().toLowerCase();
    final isRejected = map['insufficient_evidence'] == true ||
        map['is_valid'] == false ||
        map['valid'] == false ||
        rawStatus == 'rejected' ||
        rawStatus == 'invalid';

    if (isRejected) {
      final reason = map['reason']?.toString() ??
          map['rejection_reason']?.toString() ??
          map['message']?.toString() ??
          'Insufficient diagnostic evidence in the uploaded scans.';
      return AiAnalysisResponse(
        status: AnalysisStatus.rejected,
        result: map,
        aiModelVersion: modelVersion,
        errorMessage: reason,
      );
    }

    return AiAnalysisResponse(
      status: AnalysisStatus.completed,
      result: map,
      aiModelVersion: modelVersion,
    );
  }

  static Exception _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return Exception('AI server request timed out. Please try again.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final detailMsg = _extractErrorDetail(_normalizeDynamic(e.response?.data));
        return Exception(
          detailMsg ?? 'AI API returned HTTP ${status ?? 'error'}.',
        );
      case DioExceptionType.cancel:
        return Exception('AI request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        if (kIsWeb) {
          return Exception(
            'Could not reach AI API from Web browser (check that the server is running and CORS is enabled on FastAPI).',
          );
        }
        final msg = e.message ?? e.error?.toString() ?? 'Connection error';
        return Exception('Network error reaching AI API: $msg');
    }
  }

  static ({PickedUploadFile ccFile, PickedUploadFile mloFile}) _resolveCcAndMlo(
    List<PickedUploadFile> files,
  ) {
    PickedUploadFile? cc;
    PickedUploadFile? mlo;

    for (final f in files) {
      if (f.viewRole == 'cc' && cc == null) {
        cc = f;
      } else if (f.viewRole == 'mlo' && mlo == null) {
        mlo = f;
      }
    }

    final remaining =
        files.where((f) => !identical(f, cc) && !identical(f, mlo)).toList();
    cc ??= remaining.isNotEmpty ? remaining.removeAt(0) : null;
    mlo ??= remaining.isNotEmpty ? remaining.removeAt(0) : null;

    if (cc == null || mlo == null) {
      throw ArgumentError(
        'Both CC view (cc_image) and MLO view (mlo_image) files are required.',
      );
    }
    return (ccFile: cc, mloFile: mlo);
  }

  static DioMediaType _parseMediaType(PickedUploadFile file) {
    final raw = file.mimeType?.trim();
    if (raw != null && raw.contains('/')) {
      try {
        return DioMediaType.parse(raw);
      } catch (_) {}
    }
    return DioMediaType('application', 'octet-stream');
  }

  static dynamic _normalizeDynamic(dynamic data) {
    if (data is String && data.trim().isNotEmpty) {
      try {
        return jsonDecode(data);
      } catch (_) {
        return data;
      }
    }
    return data;
  }

  static Map<String, dynamic> _normalizeBodyMap(dynamic rawData) {
    final decoded = _normalizeDynamic(rawData);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    if (decoded != null) return <String, dynamic>{'result': decoded.toString()};
    return const <String, dynamic>{};
  }

  static String? _extractErrorDetail(dynamic decoded) {
    if (decoded is Map) {
      final detail = decoded['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return first['msg'].toString();
        }
        return detail.first.toString();
      }
      final msg = decoded['message'] ?? decoded['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }
    }
    return null;
  }
}

/// Creates the configured live [DioAiAnalysisService] instance.
abstract final class AiServiceFactory {
  static AiAnalysisService create() {
    return DioAiAnalysisService(
      baseUrl: AppConstants.aiApiBaseUrl.trim(),
      endpoint: AppConstants.aiPredictEndpoint,
    );
  }
}
