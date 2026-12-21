import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../core/constants/app_constants.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';
import 'ai_analysis_service.dart';
import 'mock_ai_analysis_service.dart';

/// HTTP client connecting directly to the FastAPI `POST /predict` endpoint
/// (`cc_image` and `mlo_image` multipart fields).
class HttpAiAnalysisService implements AiAnalysisService {
  HttpAiAnalysisService({
    required this.baseUrl,
    this.endpoint = '/predict',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final String endpoint;
  final http.Client _httpClient;

  @override
  Future<AiAnalysisResponse> analyzeFiles(List<PickedUploadFile> files) async {
    final (:ccFile, :mloFile) = _resolveCcAndMlo(files);

    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    final request = http.MultipartRequest('POST', uri);
    request.headers['ngrok-skip-browser-warning'] = 'true';
    request.headers['Accept'] = 'application/json';

    request.files.add(
      http.MultipartFile.fromBytes(
        'cc_image',
        ccFile.bytes,
        filename: ccFile.name,
        contentType: _parseMediaType(ccFile),
      ),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
        'mlo_image',
        mloFile.bytes,
        filename: mloFile.name,
        contentType: _parseMediaType(mloFile),
      ),
    );

    late final http.Response response;
    try {
      final streamed = await _httpClient
          .send(request)
          .timeout(const Duration(seconds: 90));
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw Exception(
        'AI server request timed out. Please try again.',
      );
    } on http.ClientException catch (e) {
      if (kIsWeb) {
        throw Exception(
          'Could not reach AI API from Web browser (check that the server is running and CORS is enabled on FastAPI).',
        );
      }
      throw Exception('Network error reaching AI API: ${e.message}');
    }

    final decoded = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detailMsg = _extractErrorDetail(decoded);
      throw Exception(
        detailMsg ?? 'AI API returned HTTP ${response.statusCode}.',
      );
    }

    final Map<String, dynamic> map = decoded is Map<String, dynamic>
        ? decoded
        : decoded is Map
            ? Map<String, dynamic>.from(decoded)
            : <String, dynamic>{'result': response.body};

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

    // Fallback when callers pass a flat list of at least 2 files.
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

  static MediaType _parseMediaType(PickedUploadFile file) {
    final raw = file.mimeType?.trim();
    if (raw != null && raw.contains('/')) {
      try {
        return MediaType.parse(raw);
      } catch (_) {}
    }
    return MediaType('application', 'octet-stream');
  }

  static dynamic _tryDecodeJson(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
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

/// Returns [HttpAiAnalysisService] unless `USE_MOCK_AI=true` or `AI_API_URL` is empty.
abstract final class AiServiceFactory {
  static AiAnalysisService create() {
    if (!AppConstants.useMockAi && AppConstants.aiApiBaseUrl.trim().isNotEmpty) {
      return HttpAiAnalysisService(
        baseUrl: AppConstants.aiApiBaseUrl.trim(),
        endpoint: AppConstants.aiPredictEndpoint,
      );
    }
    return const MockAiAnalysisService();
  }
}
