import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/image_utils.dart';
import '../../domain/entities/analysis_report.dart';
import '../common/providers.dart';
import '../history/history_provider.dart';

/// Önizleme ekranındaki analiz işlemini yöneten Riverpod notifier
class PreviewNotifier extends StateNotifier<AsyncValue<AnalysisReport?>> {
  final Ref ref;

  /// Her analiz çağrısına verilen sıra numarası; iptal edilen çağrının
  /// geç gelen sonucu bu sayede yok sayılır
  int _requestId = 0;

  PreviewNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<void> analyze(String imagePath) async {
    // Aynı fotoğraf zaten analiz edildiyse tekrar API çağrısı yapma
    final existing = state.valueOrNull;
    if (existing != null) return;

    final id = ++_requestId;
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      final bytes = await ImageUtils.fileToBytes(imagePath);
      final usecase = ref.read(analyzeImageUsecaseProvider);
      final knownAllergies = ref.read(allergyProfileProvider);
      final childAge = ref.read(childAgeProvider);
      return usecase.execute(
        bytes,
        imagePath,
        knownAllergies: knownAllergies,
        childAgeYears: childAge,
      );
    });

    // Analiz başarılıysa rapor veritabanına kaydedildi; Geçmiş listesini
    // geçersiz kıl ki yeni rapor uygulama açıkken de anında görünsün.
    // (İptal edilmiş çağrının sonucu geç gelse bile rapor DB'ye yazıldığı
    //  için invalidate doğru davranış.)
    if (result is AsyncData<AnalysisReport?> && result.value != null) {
      ref.invalidate(reportHistoryProvider);
    }

    // Bu sonuç iptal edilmiş (veya yeni bir çağrı başlamış) ise yok say
    if (id != _requestId) return;
    state = result;
  }

  /// Süren analizi iptal eder ve ekranı başlangıç durumuna döndürür
  void cancel() {
    _requestId++; // bekleyen sonucu geçersiz kıl
    state = const AsyncValue.data(null);
  }
}

final previewProvider = StateNotifierProvider.autoDispose<PreviewNotifier,
    AsyncValue<AnalysisReport?>>((ref) {
  return PreviewNotifier(ref);
});
