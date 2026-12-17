import 'package:equatable/equatable.dart';
import '../model/analysis_status.dart';
import '../model/picked_upload_file.dart';

/// Raw normalized response returned by an AI screening provider (mock or HTTP).
class AiAnalysisResponse extends Equatable {
  const AiAnalysisResponse({
    required this.status,
    this.result,
    this.aiModelVersion,
    this.errorMessage,
  });

  final AnalysisStatus status;
  final Map<String, dynamic>? result;
  final String? aiModelVersion;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, result, aiModelVersion, errorMessage];
}

/// Contract for submitting one or more medical files for AI screening.
abstract interface class AiAnalysisService {
  Future<AiAnalysisResponse> analyzeFiles(List<PickedUploadFile> files);
}
