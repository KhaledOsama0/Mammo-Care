import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../model/analysis_model.dart';
import '../model/picked_upload_file.dart';
import '../repository/analysis_repository.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({AnalysisRepository? repository})
      : _repository = repository ?? AnalysisRepository(),
        super(const ScanState());

  final AnalysisRepository _repository;

  void addFiles(
    List<PickedUploadFile> incoming, {
    required String fileTooLargeMessage,
  }) {
    if (incoming.isEmpty) return;

    final updated = List<PickedUploadFile>.from(state.files);
    String? validationError;

    for (final candidate in incoming) {
      if (candidate.size > AppConstants.maxUploadFileBytes) {
        validationError = '$fileTooLargeMessage (${candidate.name})';
        continue;
      }
      final alreadyAdded = updated.any(
        (existing) =>
            existing.name == candidate.name && existing.size == candidate.size,
      );
      if (!alreadyAdded) {
        updated.add(candidate);
      }
    }

    emit(
      state.copyWith(
        files: updated,
        errorMessage: validationError,
        clearError: validationError == null,
        clearSubmitted: true,
      ),
    );
  }

  void removeFileAt(int index) {
    if (index < 0 || index >= state.files.length) return;
    final updated = List<PickedUploadFile>.from(state.files)..removeAt(index);
    emit(state.copyWith(files: updated, clearError: true));
  }

  void clearFiles() {
    emit(const ScanState());
  }

  Future<AnalysisModel?> submitAnalysis({
    required String genericErrorMessage,
  }) async {
    if (!state.canSubmit) return null;

    emit(
      state.copyWith(
        isSubmitting: true,
        stage: AnalysisSubmissionStage.analyzing,
        clearError: true,
        clearSubmitted: true,
      ),
    );

    try {
      final result = await _repository.submitAnalysis(
        files: state.files,
        onStageChanged: (stage) {
          if (!isClosed) {
            emit(state.copyWith(stage: stage));
          }
        },
      );

      emit(
        ScanState(
          files: const [],
          isSubmitting: false,
          submittedAnalysis: result,
        ),
      );
      return result;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '').trim();
      emit(
        state.copyWith(
          isSubmitting: false,
          clearStage: true,
          errorMessage: message.isEmpty ? genericErrorMessage : message,
        ),
      );
      return null;
    }
  }
}
