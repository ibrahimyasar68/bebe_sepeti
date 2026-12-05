import 'dart:typed_data';

import '../entities/analysis_report.dart';
import '../repositories/analysis_repository.dart';

/// Bir görseli analiz edip sonucu veritabanına kaydeden use case
class AnalyzeImageUsecase {
  final AnalysisRepository repository;

  const AnalyzeImageUsecase(this.repository);

  Future<AnalysisReport> execute(
    Uint8List imageBytes,
    String imagePath, {
    List<String> knownAllergies = const [],
    int? childAgeYears,
  }) async {
    final reportText = await repository.analyzeImage(
      imageBytes,
      knownAllergies: knownAllergies,
      childAgeYears: childAgeYears,
    );
    final category = AnalysisReport.categoryFromText(reportText);

    final report = AnalysisReport(
      reportText: reportText,
      imagePath: imagePath,
      category: category,
      createdAt: DateTime.now(),
    );

    return repository.saveReport(report);
  }
}
