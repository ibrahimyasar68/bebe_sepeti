import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local/allergy_profile_service.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/local/report_dao.dart';
import '../../data/datasources/remote/gemini_datasource.dart';
import '../../data/repositories/analysis_repository_impl.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../../domain/usecases/analyze_image_usecase.dart';
import '../../domain/usecases/delete_report_usecase.dart';
import '../../domain/usecases/get_report_history_usecase.dart';

final allergyProfileServiceProvider = Provider<AllergyProfileService>((ref) {
  return AllergyProfileService();
});

/// Çocuğun bilinen alerjenlerini tutan ve güncellenmesini sağlayan provider
class AllergyProfileNotifier extends StateNotifier<List<String>> {
  final AllergyProfileService _service;

  AllergyProfileNotifier(this._service) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _service.getAllergies();
  }

  Future<void> setAllergies(List<String> allergies) async {
    state = allergies;
    await _service.saveAllergies(allergies);
  }
}

final allergyProfileProvider =
    StateNotifierProvider<AllergyProfileNotifier, List<String>>((ref) {
  return AllergyProfileNotifier(ref.watch(allergyProfileServiceProvider));
});

/// Çocuğun yaşını (yıl) tutan provider; null = belirtilmedi
class ChildAgeNotifier extends StateNotifier<int?> {
  final AllergyProfileService _service;

  ChildAgeNotifier(this._service) : super(null) {
    _load();
  }

  Future<void> _load() async {
    state = await _service.getChildAge();
  }

  Future<void> setAge(int? ageYears) async {
    state = ageYears;
    await _service.saveChildAge(ageYears);
  }
}

final childAgeProvider = StateNotifierProvider<ChildAgeNotifier, int?>((ref) {
  return ChildAgeNotifier(ref.watch(allergyProfileServiceProvider));
});

/// Uygulama genelinde paylaşılan veritabanı örneği
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final reportDaoProvider = Provider<ReportDao>((ref) {
  return ReportDao(ref.watch(appDatabaseProvider));
});

final geminiDataSourceProvider = Provider<GeminiDataSource>((ref) {
  return GeminiDataSource();
});

final analysisRepositoryProvider = Provider<AnalysisRepository>((ref) {
  return AnalysisRepositoryImpl(
    geminiDataSource: ref.watch(geminiDataSourceProvider),
    reportDao: ref.watch(reportDaoProvider),
  );
});

final analyzeImageUsecaseProvider = Provider<AnalyzeImageUsecase>((ref) {
  return AnalyzeImageUsecase(ref.watch(analysisRepositoryProvider));
});

final getReportHistoryUsecaseProvider = Provider<GetReportHistoryUsecase>((ref) {
  return GetReportHistoryUsecase(ref.watch(analysisRepositoryProvider));
});

final deleteReportUsecaseProvider = Provider<DeleteReportUsecase>((ref) {
  return DeleteReportUsecase(ref.watch(analysisRepositoryProvider));
});
