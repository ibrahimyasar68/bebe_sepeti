import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../datasources/local/report_dao.dart';
import '../datasources/remote/gemini_datasource.dart';
import '../models/report_model.dart';

/// AnalysisRepository sözleşmesinin Gemini + Drift kullanan implementasyonu
class AnalysisRepositoryImpl implements AnalysisRepository {
  final GeminiDataSource geminiDataSource;
  final ReportDao reportDao;

  const AnalysisRepositoryImpl({
    required this.geminiDataSource,
    required this.reportDao,
  });

  @override
  Future<String> analyzeImage(
    Uint8List imageBytes, {
    List<String> knownAllergies = const [],
    int? childAgeYears,
  }) {
    return geminiDataSource.analyzeImage(
      imageBytes,
      knownAllergies: knownAllergies,
      childAgeYears: childAgeYears,
    );
  }

  @override
  Future<AnalysisReport> saveReport(AnalysisReport report) async {
    // Kamera/galeri görselleri önbellekte durur ve işletim sistemi tarafından
    // silinebilir; raporla birlikte kalıcı klasöre kopyalanır
    final persisted = report.copyWith(
      imagePath: await _persistImage(report.imagePath),
    );
    final id = await reportDao.insertReport(ReportModel.toCompanion(persisted));
    return persisted.copyWith(id: id);
  }

  Future<String> _persistImage(String sourcePath) async {
    try {
      final source = File(sourcePath);
      if (!await source.exists()) return sourcePath;

      final docsDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(docsDir.path, 'report_images'));
      await imagesDir.create(recursive: true);

      final targetPath = p.join(
        imagesDir.path,
        'rapor_${DateTime.now().millisecondsSinceEpoch}${p.extension(sourcePath)}',
      );
      await source.copy(targetPath);
      return targetPath;
    } catch (_) {
      // Kopyalama başarısız olursa rapor yine de mevcut yolla kaydedilir
      return sourcePath;
    }
  }

  @override
  Future<List<AnalysisReport>> getReportHistory() async {
    final rows = await reportDao.getAllReports();
    return rows.map(ReportModel.fromDrift).toList();
  }

  @override
  Future<void> deleteReport(int id) async {
    final row = await reportDao.getReportById(id);
    await reportDao.deleteReportById(id);

    // Rapora ait görsel uygulamanın kendi kopyası; sahipsiz kalmaması için sil
    if (row != null) {
      try {
        final file = File(row.imagePath);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Görsel silinemese de rapor silme işlemi başarısız sayılmaz
      }
    }
  }
}
