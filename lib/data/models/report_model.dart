import '../../domain/entities/analysis_report.dart';
import '../datasources/local/app_database.dart';

/// Drift veritabanı satırı ile domain entity arasında dönüşüm yapan model
class ReportModel {
  static AnalysisReport fromDrift(Report row) {
    return AnalysisReport(
      id: row.id,
      reportText: row.reportText,
      imagePath: row.imagePath,
      category: _categoryFromString(row.category),
      createdAt: row.createdAt,
    );
  }

  static ReportsCompanion toCompanion(AnalysisReport report) {
    return ReportsCompanion.insert(
      reportText: report.reportText,
      imagePath: report.imagePath,
      category: report.categoryLabel,
      createdAt: report.createdAt,
    );
  }

  static ReportCategory _categoryFromString(String value) {
    switch (value) {
      case 'yiyecek':
        return ReportCategory.yiyecek;
      case 'oyuncak':
        return ReportCategory.oyuncak;
      case 'elbise':
        return ReportCategory.elbise;
      default:
        return ReportCategory.bilinmiyor;
    }
  }
}
