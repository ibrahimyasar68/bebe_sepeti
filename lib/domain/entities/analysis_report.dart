/// Ürün kategorisi: yiyecek, oyuncak, elbise veya kozmetik/bakım
enum ReportCategory { yiyecek, oyuncak, elbise, kozmetik, bilinmiyor }

/// Yapay zeka analizinin saf domain modeli (UI ve veritabanından bağımsız)
class AnalysisReport {
  final int? id;
  final String reportText;
  final String imagePath;
  final ReportCategory category;
  final DateTime createdAt;

  const AnalysisReport({
    this.id,
    required this.reportText,
    required this.imagePath,
    required this.category,
    required this.createdAt,
  });

  AnalysisReport copyWith({int? id, String? imagePath}) {
    return AnalysisReport(
      id: id ?? this.id,
      reportText: reportText,
      imagePath: imagePath ?? this.imagePath,
      category: category,
      createdAt: createdAt,
    );
  }

  /// Rapor metninden kategoriyi tespit eder. Önce makine-okunur
  /// "KATEGORİ:" satırına bakar; yoksa (eski kayıtlar) emoji
  /// başlıklarından tahmin eder.
  static ReportCategory categoryFromText(String text) {
    final match = RegExp(r'KATEGORİ\s*:\s*(.+)').firstMatch(text);
    if (match != null) {
      // Türkçe İ/i dönüşümü güvenilir olmadığından iki yazım da denetlenir
      final value = match.group(1)!;
      if (value.contains('YİYECEK') || value.contains('Yiyecek')) {
        return ReportCategory.yiyecek;
      }
      if (value.contains('OYUNCAK') || value.contains('Oyuncak')) {
        return ReportCategory.oyuncak;
      }
      if (value.contains('ELBİSE') || value.contains('Elbise')) {
        return ReportCategory.elbise;
      }
      if (value.contains('KOZMETİK') || value.contains('Kozmetik')) {
        return ReportCategory.kozmetik;
      }
      return ReportCategory.bilinmiyor;
    }
    if (text.contains('ÜRÜN ADI') || text.contains('🍎')) {
      return ReportCategory.yiyecek;
    }
    if (text.contains('OYUNCAK TÜRÜ') || text.contains('🧸')) {
      return ReportCategory.oyuncak;
    }
    if (text.contains('KUMAŞ TÜRÜ') || text.contains('👗')) {
      return ReportCategory.elbise;
    }
    if (text.contains('🧴')) {
      return ReportCategory.kozmetik;
    }
    return ReportCategory.bilinmiyor;
  }

  String get categoryLabel {
    switch (category) {
      case ReportCategory.yiyecek:
        return 'yiyecek';
      case ReportCategory.oyuncak:
        return 'oyuncak';
      case ReportCategory.elbise:
        return 'elbise';
      case ReportCategory.kozmetik:
        return 'kozmetik';
      case ReportCategory.bilinmiyor:
        return 'bilinmiyor';
    }
  }
}
