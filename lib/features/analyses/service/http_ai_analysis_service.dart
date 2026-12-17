import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';
import 'ai_analysis_service.dart';
import 'mock_ai_analysis_service.dart';

/// HTTP client implementation ready to connect to an external FastAPI / Azure /
/// Modal AI endpoint once `AI_API_URL` is provided via `--dart-define`.
class HttpAiAnalysisService implements AiAnalysisService {
  HttpAiAnalysisService({
    required this.baseUrl,
    this.endpoint = '/predict',
    this.fieldName = 'files',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final String endpoint;
  final String fieldName;
  final http.Client _httpClient;

  @override
  Future<AiAnalysisResponse> analyzeFiles(List<PickedUploadFile> files) async {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath =
        endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    final request = http.MultipartRequest('POST', uri);
    request.headers['ngrok-skip-browser-warning'] = 'true';

    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          fieldName,
          file.bytes,
          filename: file.name,
        ),
      );
    }

    final streamed = await _httpClient
        .send(request)
        .timeout(const Duration(seconds: 90));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'AI API returned HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    final Map<String, dynamic> map = decoded is Map<String, dynamic>
        ? decoded
        : decoded is Map
            ? Map<String, dynamic>.from(decoded)
            : <String, dynamic>{'result': decoded.toString()};

    final rawStatus = map['status']?.toString().toLowerCase();
    final isRejected = map['is_valid'] == false ||
        map['valid'] == false ||
        rawStatus == 'rejected' ||
        rawStatus == 'invalid';

    if (isRejected) {
      final reason = map['rejection_reason']?.toString() ??
          map['reason']?.toString() ??
          map['message']?.toString() ??
          'File rejected by AI validation.';
      return AiAnalysisResponse(
        status: AnalysisStatus.rejected,
        result: map,
        aiModelVersion: map['model_version']?.toString(),
        errorMessage: reason,
      );
    }

    return AiAnalysisResponse(
      status: AnalysisStatus.completed,
      result: map,
      aiModelVersion: map['model_version']?.toString(),
    );
  }
}

/// Returns [HttpAiAnalysisService] when `AI_API_URL` is configured,
/// otherwise falls back cleanly to [MockAiAnalysisService].
abstract final class AiServiceFactory {
  static AiAnalysisService create() {
    if (AppConstants.aiApiBaseUrl.trim().isNotEmpty) {
      return HttpAiAnalysisService(
        baseUrl: AppConstants.aiApiBaseUrl.trim(),
        endpoint: AppConstants.aiPredictEndpoint,
      );
    }
    return const MockAiAnalysisService();
  }
}
