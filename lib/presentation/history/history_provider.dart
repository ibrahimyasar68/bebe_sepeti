import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/analysis_report.dart';
import '../common/providers.dart';
import '../widgets/safety_badge.dart';

/// Geçmiş raporları yükleyen ve silinmesini yöneten notifier
class ReportHistoryNotifier extends AsyncNotifier<List<AnalysisReport>> {
  @override
  Future<List<AnalysisReport>> build() {
    return ref.watch(getReportHistoryUsecaseProvider).execute();
  }

  /// Raporu önce listeden düşürür (kaydırma animasyonu takılmasın diye),
  /// ardından veritabanından siler.
  Future<void> deleteReport(AnalysisReport report) async {
    final id = report.id;
    if (id == null) return;

    final current = state.valueOrNull ?? [];
    state = AsyncData(current.where((r) => r.id != id).toList());

    await ref.read(deleteReportUsecaseProvider).execute(id);
  }

  /// Listeyi veritabanından yeniden yükler (aşağı çekerek yenileme)
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final reportHistoryProvider =
    AsyncNotifierProvider<ReportHistoryNotifier, List<AnalysisReport>>(
  ReportHistoryNotifier.new,
);

// --- Arama / filtreleme ---

/// Geçmiş listesine uygulanan arama metni ve filtreler
class HistoryFilter {
  final String query;
  final Set<ReportCategory> categories;
  final Set<SafetyLevel> levels;

  const HistoryFilter({
    this.query = '',
    this.categories = const {},
    this.levels = const {},
  });

  bool get isActive =>
      query.trim().isNotEmpty || categories.isNotEmpty || levels.isNotEmpty;

  HistoryFilter copyWith({
    String? query,
    Set<ReportCategory>? categories,
    Set<SafetyLevel>? levels,
  }) {
    return HistoryFilter(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      levels: levels ?? this.levels,
    );
  }
}

class HistoryFilterNotifier extends StateNotifier<HistoryFilter> {
  HistoryFilterNotifier() : super(const HistoryFilter());

  void setQuery(String q) => state = state.copyWith(query: q);

  void toggleCategory(ReportCategory c) {
    final next = Set<ReportCategory>.from(state.categories);
    next.contains(c) ? next.remove(c) : next.add(c);
    state = state.copyWith(categories: next);
  }

  void toggleLevel(SafetyLevel l) {
    final next = Set<SafetyLevel>.from(state.levels);
    next.contains(l) ? next.remove(l) : next.add(l);
    state = state.copyWith(levels: next);
  }

  void clear() => state = const HistoryFilter();
}

final historyFilterProvider =
    StateNotifierProvider<HistoryFilterNotifier, HistoryFilter>((ref) {
  return HistoryFilterNotifier();
});

/// Türkçe büyük/küçük harf farkını yok sayan basit normalize
String _trLower(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase();

/// Verilen raporlara arama + filtreleri uygular
List<AnalysisReport> applyHistoryFilter(
  List<AnalysisReport> reports,
  HistoryFilter filter,
) {
  final q = _trLower(filter.query.trim());
  return reports.where((r) {
    if (filter.categories.isNotEmpty &&
        !filter.categories.contains(r.category)) {
      return false;
    }
    if (filter.levels.isNotEmpty) {
      final level = SafetyBadge.levelFromReportText(r.reportText);
      if (!filter.levels.contains(level)) return false;
    }
    if (q.isNotEmpty) {
      final haystack = _trLower('${r.categoryLabel} ${r.reportText}');
      if (!haystack.contains(q)) return false;
    }
    return true;
  }).toList();
}
