import 'package:equatable/equatable.dart';
import '../model/analysis_model.dart';
import '../model/picked_upload_file.dart';
import '../repository/analysis_repository.dart';

class ScanState extends Equatable {
  const ScanState({
    this.ccFile,
    this.mloFile,
    this.extraFiles = const [],
    this.isSubmitting = false,
    this.stage,
    this.errorMessage,
    this.submittedAnalysis,
  });

  final PickedUploadFile? ccFile;
  final PickedUploadFile? mloFile;
  final List<PickedUploadFile> extraFiles;
  final bool isSubmitting;
  final AnalysisSubmissionStage? stage;
  final String? errorMessage;
  final AnalysisModel? submittedAnalysis;

  List<PickedUploadFile> get allFiles => [
        if (ccFile != null) ccFile!,
        if (mloFile != null) mloFile!,
        ...extraFiles,
      ];

  bool get canSubmit => ccFile != null && mloFile != null && !isSubmitting;

  ScanState copyWith({
    PickedUploadFile? ccFile,
    bool clearCc = false,
    PickedUploadFile? mloFile,
    bool clearMlo = false,
    List<PickedUploadFile>? extraFiles,
    bool? isSubmitting,
    AnalysisSubmissionStage? stage,
    bool clearStage = false,
    String? errorMessage,
    bool clearError = false,
    AnalysisModel? submittedAnalysis,
    bool clearSubmitted = false,
  }) {
    return ScanState(
      ccFile: clearCc ? null : (ccFile ?? this.ccFile),
      mloFile: clearMlo ? null : (mloFile ?? this.mloFile),
      extraFiles: extraFiles ?? this.extraFiles,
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
        ccFile,
        mloFile,
        extraFiles,
        isSubmitting,
        stage,
        errorMessage,
        submittedAnalysis,
      ];
}
