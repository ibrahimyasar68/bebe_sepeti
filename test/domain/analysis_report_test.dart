import 'package:bebe_sepeti/domain/entities/analysis_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnalysisReport.categoryFromText', () {
    test('yiyecek raporu doğru tespit edilir', () {
      const text = '🍎 ÜRÜN ADI: Muz\n✅ UYGUNLUK: Güvenli';
      expect(AnalysisReport.categoryFromText(text), ReportCategory.yiyecek);
    });

    test('oyuncak raporu doğru tespit edilir', () {
      const text = '🧸 OYUNCAK TÜRÜ: Yumuşak Oyuncak Ayı';
      expect(AnalysisReport.categoryFromText(text), ReportCategory.oyuncak);
    });

    test('elbise raporu doğru tespit edilir', () {
      const text = '👗 KUMAŞ TÜRÜ: %100 Pamuk';
      expect(AnalysisReport.categoryFromText(text), ReportCategory.elbise);
    });

    test('bilinmeyen rapor bilinmiyor olarak işaretlenir', () {
      const text = 'Bu bir nesne değil.';
      expect(AnalysisReport.categoryFromText(text), ReportCategory.bilinmiyor);
    });
  });
}
