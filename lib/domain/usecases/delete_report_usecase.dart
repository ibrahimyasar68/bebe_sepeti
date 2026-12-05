import '../repositories/analysis_repository.dart';

/// Kaydedilmiş bir raporu silen use case
class DeleteReportUsecase {
  final AnalysisRepository repository;

  const DeleteReportUsecase(this.repository);

  Future<void> execute(int id) => repository.deleteReport(id);
}
