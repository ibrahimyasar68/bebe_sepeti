import 'package:bebe_sepeti/domain/entities/analysis_report.dart';
import 'package:bebe_sepeti/presentation/history/history_provider.dart';
import 'package:bebe_sepeti/presentation/widgets/safety_badge.dart';
import 'package:flutter_test/flutter_test.dart';

AnalysisReport _report({
  required int id,
  required ReportCategory category,
  required String reportText,
}) {
  return AnalysisReport(
    id: id,
    reportText: reportText,
    imagePath: '/tmp/$id.jpg',
    category: category,
    createdAt: DateTime(2026, 7, 1),
  );
}

void main() {
  final reports = [
    _report(
      id: 1,
      category: ReportCategory.yiyecek,
      reportText: 'DURUM: GÜVENLİ\nKATEGORİ: YİYECEK\nÖZET: Elma püresi.',
    ),
    _report(
      id: 2,
      category: ReportCategory.oyuncak,
      reportText: 'DURUM: UYGUN DEĞİL\nKATEGORİ: OYUNCAK\nÖZET: Boğulma riski var.',
    ),
    _report(
      id: 3,
      category: ReportCategory.kozmetik,
      reportText: 'DURUM: DİKKAT\nKATEGORİ: KOZMETİK\nÖZET: Parfüm içerir.',
    ),
  ];

  test('boş filtre tüm raporları döndürür', () {
    final result = applyHistoryFilter(reports, const HistoryFilter());
    expect(result.length, 3);
  });

  test('kategori filtresi yalnızca o kategoriyi döndürür', () {
    final result = applyHistoryFilter(
      reports,
      const HistoryFilter(categories: {ReportCategory.oyuncak}),
    );
    expect(result.map((r) => r.id), [2]);
  });

  test('güvenlik seviyesi filtresi çalışır', () {
    final result = applyHistoryFilter(
      reports,
      const HistoryFilter(levels: {SafetyLevel.danger}),
    );
    expect(result.map((r) => r.id), [2]);
  });

  test('metin araması büyük/küçük harf duyarsızdır', () {
    final result =
        applyHistoryFilter(reports, const HistoryFilter(query: 'PARFÜM'));
    expect(result.map((r) => r.id), [3]);
  });

  test('kategori + seviye birlikte kesişim uygular', () {
    final result = applyHistoryFilter(
      reports,
      const HistoryFilter(
        categories: {ReportCategory.yiyecek},
        levels: {SafetyLevel.danger},
      ),
    );
    expect(result, isEmpty);
  });
}
