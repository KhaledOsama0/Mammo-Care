import 'package:equatable/equatable.dart';
import '../model/analysis_model.dart';
import '../model/picked_upload_file.dart';
import '../repository/analysis_repository.dart';

class ScanState extends Equatable {
  const ScanState({
    this.files = const [],
    this.isSubmitting = false,
    this.stage,
    this.errorMessage,
    this.submittedAnalysis,
  });

  final List<PickedUploadFile> files;
  final bool isSubmitting;
  final AnalysisSubmissionStage? stage;
  final String? errorMessage;
  final AnalysisModel? submittedAnalysis;

  bool get canSubmit => files.isNotEmpty && !isSubmitting;

  ScanState copyWith({
    List<PickedUploadFile>? files,
    bool? isSubmitting,
    AnalysisSubmissionStage? stage,
    bool clearStage = false,
    String? errorMessage,
    bool clearError = false,
    AnalysisModel? submittedAnalysis,
    bool clearSubmitted = false,
  }) {
    return ScanState(
      files: files ?? this.files,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      stage: clearStage ? null : (stage ?? this.stage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      submittedAnalysis: clearSubmitted
          ? null
          : (submittedAnalysis ?? this.submittedAnalysis),
    );
  }

  @override
  List<Object?> get props => [
        files,
        isSubmitting,
        stage,
        errorMessage,
        submittedAnalysis,
      ];
}
