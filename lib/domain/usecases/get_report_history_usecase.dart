import '../entities/analysis_report.dart';
import '../repositories/analysis_repository.dart';

/// Kaydedilmiş geçmiş raporları getiren use case
class GetReportHistoryUsecase {
  final AnalysisRepository repository;

  const GetReportHistoryUsecase(this.repository);

  Future<List<AnalysisReport>> execute() => repository.getReportHistory();
}
