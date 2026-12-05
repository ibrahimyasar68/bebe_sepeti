import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/utils/pdf_generator.dart';
import '../../domain/entities/analysis_report.dart';

/// Sonuç ekranındaki PDF/paylaşım gibi yan eylemleri yöneten provider
class ResultActionsNotifier extends StateNotifier<AsyncValue<void>> {
  ResultActionsNotifier() : super(const AsyncValue.data(null));

  Future<String?> savePdf(AnalysisReport report) async {
    state = const AsyncValue.loading();
    String? path;
    state = await AsyncValue.guard(() async {
      final file = await PdfGenerator.generateReportPdf(report);
      path = file.path;
    });
    return path;
  }
}

final resultActionsProvider =
    StateNotifierProvider<ResultActionsNotifier, AsyncValue<void>>((ref) {
  return ResultActionsNotifier();
});

/// Rapor metnini sesli okuyan TTS durumunu yöneten provider
class TtsNotifier extends StateNotifier<bool> {
  final FlutterTts _tts = FlutterTts();

  TtsNotifier() : super(false) {
    _tts.setLanguage('tr-TR');
    _tts.setCompletionHandler(() => state = false);
    _tts.setCancelHandler(() => state = false);
  }

  Future<void> toggle(String text) async {
    if (state) {
      await _tts.stop();
      state = false;
    } else {
      state = true;
      await _tts.speak(text);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}

/// autoDispose: sonuç ekranı kapanınca notifier dispose olur ve okuma durur
final ttsProvider = StateNotifierProvider.autoDispose<TtsNotifier, bool>((ref) {
  return TtsNotifier();
});
