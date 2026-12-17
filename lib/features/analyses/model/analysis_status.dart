enum AnalysisStatus {
  pending('pending'),
  completed('completed'),
  rejected('rejected'),
  failed('failed');

  const AnalysisStatus(this.dbValue);

  final String dbValue;

  static AnalysisStatus fromString(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'pending':
        return AnalysisStatus.pending;
      case 'rejected':
        return AnalysisStatus.rejected;
      case 'failed':
        return AnalysisStatus.failed;
      case 'completed':
      default:
        return AnalysisStatus.completed;
    }
  }
}
