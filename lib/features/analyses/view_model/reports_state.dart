import 'package:equatable/equatable.dart';
import '../model/analysis_model.dart';
import '../model/analysis_result_details.dart';
import '../model/analysis_status.dart';

enum ReportsFilter {
  all,
  completed,
  needsAttention,
  rejected,
}

enum ReportsLoadStatus {
  initial,
  loading,
  loaded,
  error,
}

class ReportsState extends Equatable {
  const ReportsState({
    this.loadStatus = ReportsLoadStatus.initial,
    this.analyses = const [],
    this.filter = ReportsFilter.all,
    this.deletingId,
    this.errorMessage,
  });

  final ReportsLoadStatus loadStatus;
  final List<AnalysisModel> analyses;
  final ReportsFilter filter;
  final String? deletingId;
  final String? errorMessage;

  List<AnalysisModel> get filteredAnalyses {
    switch (filter) {
      case ReportsFilter.all:
        return analyses;
      case ReportsFilter.completed:
        return analyses
            .where((a) => a.status == AnalysisStatus.completed)
            .toList();
      case ReportsFilter.needsAttention:
        return analyses
            .where((a) => a.details.tone == ResultRiskTone.needsAttention)
            .toList();
      case ReportsFilter.rejected:
        return analyses
            .where(
              (a) =>
                  a.status == AnalysisStatus.rejected ||
                  a.status == AnalysisStatus.failed,
            )
            .toList();
    }
  }

  int get totalCount => analyses.length;

  int get thisYearCount {
    final currentYear = DateTime.now().year;
    return analyses.where((a) => a.displayDate.year == currentYear).length;
  }

  int get needActionCount => analyses
      .where((a) => a.details.requiresFollowUp)
      .length;

  ReportsState copyWith({
    ReportsLoadStatus? loadStatus,
    List<AnalysisModel>? analyses,
    ReportsFilter? filter,
    String? deletingId,
    bool clearDeleting = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportsState(
      loadStatus: loadStatus ?? this.loadStatus,
      analyses: analyses ?? this.analyses,
      filter: filter ?? this.filter,
      deletingId: clearDeleting ? null : (deletingId ?? this.deletingId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        loadStatus,
        analyses,
        filter,
        deletingId,
        errorMessage,
      ];
}
