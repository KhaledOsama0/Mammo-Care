import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_error_formatter.dart';
import '../model/analysis_model.dart';
import '../model/picked_upload_file.dart';
import '../repository/analysis_repository.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({AnalysisRepository? repository})
      : _repository = repository ?? AnalysisRepository(),
        super(const ScanState());

  final AnalysisRepository _repository;

  void setCcFile(
    PickedUploadFile file, {
    required String fileTooLargeMessage,
  }) {
    if (file.size > AppConstants.maxUploadFileBytes) {
      emit(
        state.copyWith(
          errorMessage: '$fileTooLargeMessage (${file.name})',
          clearSubmitted: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        ccFile: file.copyWith(viewRole: 'cc'),
        clearError: true,
        clearSubmitted: true,
      ),
    );
  }

  void clearCcFile() {
    emit(state.copyWith(clearCc: true, clearError: true));
  }

  void setMloFile(
    PickedUploadFile file, {
    required String fileTooLargeMessage,
  }) {
    if (file.size > AppConstants.maxUploadFileBytes) {
      emit(
        state.copyWith(
          errorMessage: '$fileTooLargeMessage (${file.name})',
          clearSubmitted: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        mloFile: file.copyWith(viewRole: 'mlo'),
        clearError: true,
        clearSubmitted: true,
      ),
    );
  }

  void clearMloFile() {
    emit(state.copyWith(clearMlo: true, clearError: true));
  }

  void addExtraFiles(
    List<PickedUploadFile> incoming, {
    required String fileTooLargeMessage,
  }) {
    if (incoming.isEmpty) return;

    final updated = List<PickedUploadFile>.from(state.extraFiles);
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
        extraFiles: updated,
        errorMessage: validationError,
        clearError: validationError == null,
        clearSubmitted: true,
      ),
    );
  }

  void removeExtraFileAt(int index) {
    if (index < 0 || index >= state.extraFiles.length) return;
    final updated = List<PickedUploadFile>.from(state.extraFiles)
      ..removeAt(index);
    emit(state.copyWith(extraFiles: updated, clearError: true));
  }

  void clearAll() {
    emit(const ScanState());
  }

  Future<AnalysisModel?> submitAnalysis({
    required String genericErrorMessage,
    bool isArabic = false,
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
        files: state.allFiles,
        onStageChanged: (stage) {
          if (!isClosed) {
            emit(state.copyWith(stage: stage));
          }
        },
      );

      emit(
        ScanState(
          isSubmitting: false,
          submittedAnalysis: result,
        ),
      );
      return result;
    } catch (e) {
      final message = AppErrorFormatter.format(
        e,
        isArabic: isArabic,
        fallback: genericErrorMessage,
      );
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
