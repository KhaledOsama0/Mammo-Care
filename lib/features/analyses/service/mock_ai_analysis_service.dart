import '../model/analysis_result_details.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';
import 'ai_analysis_service.dart';

/// Simulated AI screening service used until the external AI API URL is wired.
///
/// Produces a `result` JSON payload compatible with `public.analyses.result`
/// and enriches it with BI-RADS category, confidence, findings, and bilingual
/// recommendations based on the outcome.
class MockAiAnalysisService implements AiAnalysisService {
  const MockAiAnalysisService({
    this.simulatedDelay = const Duration(milliseconds: 1100),
  });

  final Duration simulatedDelay;

  @override
  Future<AiAnalysisResponse> analyzeFiles(List<PickedUploadFile> files) async {
    if (files.isEmpty) {
      throw ArgumentError('At least one file is required for AI analysis.');
    }

    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final joinedNames = files.map((f) => f.name.toLowerCase()).join(' ');

    if (_containsAny(joinedNames, ['reject', 'invalid', 'blur', 'corrupt'])) {
      const reason =
          'The uploaded file appears blurry or does not match a valid breast screening scan.';
      return AiAnalysisResponse(
        status: AnalysisStatus.rejected,
        aiModelVersion: 'mammo-mock-v1.0',
        errorMessage: reason,
        result: {
          'result': 'Invalid / Unrecognized',
          'is_valid': false,
          'rejection_reason': reason,
          'analyzed_files_count': files.length,
          'is_mock': true,
        },
      );
    }

    late final String label;
    late final double confidence;
    if (_containsAny(joinedNames, ['malignant', 'suspicious', 'high', 'alert'])) {
      label = 'Suspicious Finding';
      confidence = 0.89;
    } else if (_containsAny(joinedNames, ['normal', 'clear', 'healthy'])) {
      label = 'Normal';
      confidence = 0.96;
    } else if (_containsAny(joinedNames, ['benign', 'low'])) {
      label = 'Benign';
      confidence = 0.93;
    } else {
      // Deterministic outcome based on file names & sizes so testing stays repeatable.
      final seed = files.fold<int>(
        0,
        (acc, file) => acc + file.name.hashCode.abs() + file.size,
      );
      const outcomes = [
        ('Benign', 0.93),
        ('Normal', 0.96),
        ('Suspicious Finding', 0.88),
      ];
      final picked = outcomes[seed % outcomes.length];
      label = picked.$1;
      confidence = picked.$2;
    }

    final basePayload = <String, dynamic>{
      'result': label,
      'confidence': confidence,
      'is_valid': true,
      'is_mock': true,
    };

    final enriched = AnalysisResultDetails.fromJson(
      basePayload,
      status: AnalysisStatus.completed,
    );

    return AiAnalysisResponse(
      status: AnalysisStatus.completed,
      aiModelVersion: 'mammo-mock-v1.0',
      result: {
        'result': label,
        'birads': enriched.biradsCategory,
        'confidence': enriched.confidence,
        'summary_en': enriched.summaryEn,
        'summary_ar': enriched.summaryAr,
        'findings_en': enriched.findingsEn,
        'findings_ar': enriched.findingsAr,
        'recommendations_en': enriched.recommendationsEn,
        'recommendations_ar': enriched.recommendationsAr,
        'analyzed_files': files.map((f) => f.name).toList(),
        'analyzed_files_count': files.length,
        'is_valid': true,
        'is_mock': true,
      },
    );
  }

  static bool _containsAny(String source, List<String> terms) =>
      terms.any(source.contains);
}
