import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_error_formatter.dart';
import '../model/analysis_model.dart';
import '../repository/analysis_repository.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({AnalysisRepository? repository})
      : _repository = repository ?? AnalysisRepository(),
        super(const ReportsState());

  final AnalysisRepository _repository;

  Future<void> loadReports({bool isArabic = false}) async {
    emit(
      state.copyWith(
        loadStatus: ReportsLoadStatus.loading,
        clearError: true,
      ),
    );

    try {
      final list = await _repository.getMyAnalyses();
      emit(
        state.copyWith(
          loadStatus: ReportsLoadStatus.loaded,
          analyses: list,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadStatus: ReportsLoadStatus.error,
          errorMessage: AppErrorFormatter.format(e, isArabic: isArabic),
        ),
      );
    }
  }

  void setFilter(ReportsFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  void reset() {
    emit(const ReportsState());
  }

  void prependAnalysis(AnalysisModel analysis) {
    final existing =
        state.analyses.where((item) => item.id != analysis.id).toList();
    emit(
      state.copyWith(
        loadStatus: ReportsLoadStatus.loaded,
        analyses: [analysis, ...existing],
      ),
    );
  }

  Future<bool> deleteReport(
    AnalysisModel analysis, {
    bool isArabic = false,
  }) async {
    emit(state.copyWith(deletingId: analysis.id, clearError: true));
    try {
      await _repository.deleteAnalysis(analysis);
      final remaining =
          state.analyses.where((item) => item.id != analysis.id).toList();
      emit(
        state.copyWith(
          analyses: remaining,
          clearDeleting: true,
        ),
      );
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          clearDeleting: true,
          errorMessage: AppErrorFormatter.format(e, isArabic: isArabic),
        ),
      );
      return false;
    }
  }
}
