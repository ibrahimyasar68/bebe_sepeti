import 'dart:typed_data';

import '../entities/analysis_report.dart';

/// Analiz işlemleri için abstract repository sözleşmesi
abstract class AnalysisRepository {
  /// Görseli yapay zekaya gönderir ve rapor metnini döndürür.
  /// [knownAllergies] verilirse rapor bu alerjenlere özel uyarı içerir;
  /// [childAgeYears] verilirse değerlendirme o yaşa göre kişiselleştirilir.
  Future<String> analyzeImage(
    Uint8List imageBytes, {
    List<String> knownAllergies,
    int? childAgeYears,
  });

  /// Bir raporu yerel veritabanına kaydeder; görseli kalıcı depoya taşıyıp
  /// id ve kalıcı görsel yolu atanmış raporu döndürür
  Future<AnalysisReport> saveReport(AnalysisReport report);

  /// Kaydedilmiş tüm raporları en yeniden eskiye sıralı döndürür
  Future<List<AnalysisReport>> getReportHistory();

  /// Belirtilen raporu veritabanından siler
  Future<void> deleteReport(int id);
}
