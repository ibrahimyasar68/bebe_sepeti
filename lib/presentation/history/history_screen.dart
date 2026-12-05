import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/analysis_report.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/safety_badge.dart';
import 'history_provider.dart';

/// Önceden yapılan analizlerin listelendiği, aranıp filtrelenebilen ekran
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();

  static const _categoryLabels = {
    ReportCategory.yiyecek: 'Yiyecek',
    ReportCategory.oyuncak: 'Oyuncak',
    ReportCategory.elbise: 'Elbise',
    ReportCategory.kozmetik: 'Kozmetik',
  };

  static const _levelLabels = {
    SafetyLevel.safe: ('Güvenli', AppColors.safeGreen),
    SafetyLevel.warning: ('Dikkat', AppColors.warningOrange),
    SafetyLevel.danger: ('Uygun Değil', AppColors.dangerRed),
    SafetyLevel.unknown: ('Belirsiz', AppColors.unknownGrey),
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(reportHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.history)),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: historyAsync.when(
        data: (allReports) {
          // Hiç rapor yoksa arama/filtre göstermeden boş durumu göster
          if (allReports.isEmpty) {
            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(reportHistoryProvider.notifier).refresh(),
              child: _EmptyHistory(onStart: () => context.go('/camera')),
            );
          }

          final filter = ref.watch(historyFilterProvider);
          final filtered = applyHistoryFilter(allReports, filter);

          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(filter),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(reportHistoryProvider.notifier).refresh(),
                  child: filtered.isEmpty
                      ? _buildNoMatch()
                      : ListView(
                          padding: const EdgeInsets.all(12),
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: _buildGroupedItems(filtered),
                        ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text(AppStrings.errorGeneric)),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(historyFilterProvider.notifier).setQuery('');
                    setState(() {});
                  },
                ),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onChanged: (value) {
          ref.read(historyFilterProvider.notifier).setQuery(value);
          setState(() {}); // temizle ikonunu güncellemek için
        },
      ),
    );
  }

  Widget _buildFilterChips(HistoryFilter filter) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final entry in _categoryLabels.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(entry.value),
                selected: filter.categories.contains(entry.key),
                onSelected: (_) => ref
                    .read(historyFilterProvider.notifier)
                    .toggleCategory(entry.key),
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: VerticalDivider(width: 1),
          ),
          for (final entry in _levelLabels.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(entry.value.$1),
                selected: filter.levels.contains(entry.key),
                selectedColor: entry.value.$2.withValues(alpha: 0.25),
                checkmarkColor: entry.value.$2,
                onSelected: (_) => ref
                    .read(historyFilterProvider.notifier)
                    .toggleLevel(entry.key),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoMatch() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.search_off,
            size: 72,
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)),
        const SizedBox(height: 16),
        const Center(child: Text(AppStrings.noMatch)),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () {
              _searchController.clear();
              ref.read(historyFilterProvider.notifier).clear();
              setState(() {});
            },
            icon: const Icon(Icons.filter_alt_off),
            label: const Text(AppStrings.clearFilters),
          ),
        ),
      ],
    );
  }

  /// Raporları "Bugün / Dün / tarih" başlıkları altında gruplar
  List<Widget> _buildGroupedItems(List<AnalysisReport> reports) {
    final items = <Widget>[];
    String? lastLabel;
    for (final report in reports) {
      final label = ReportDateFormatter.groupLabel(report.createdAt);
      if (label != lastLabel) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 12, bottom: 4),
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        );
        lastLabel = label;
      }
      items.add(_buildDismissibleTile(report));
    }
    return items;
  }

  Widget _buildDismissibleTile(AnalysisReport report) {
    return Dismissible(
      key: ValueKey(report.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onError,
        ),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) {
        ref.read(reportHistoryProvider.notifier).deleteReport(report);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(AppStrings.reportDeleted)),
          );
      },
      child: Card(
        child: ListTile(
          leading: Hero(
            tag: 'report-img-${report.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(report.imagePath),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          title: Text(report.categoryLabel.toUpperCase()),
          subtitle: Text(ReportDateFormatter.time(report.createdAt)),
          trailing: SafetyBadge.fromReportText(report.reportText),
          onTap: () => context.push('/result', extra: report),
        ),
      ),
    );
  }

  /// Silme onayı diyaloğu; kullanıcı onaylarsa true döner
  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.deleteReportTitle),
        content: const Text(AppStrings.deleteReportMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}

/// Hiç rapor yokken gösterilen bilgilendirici boş durum
class _EmptyHistory extends StatelessWidget {
  final VoidCallback onStart;

  const _EmptyHistory({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // İçerik boş olsa da aşağı çekerek yenileme çalışsın diye kaydırılabilir
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.photo_library_outlined,
            size: 96, color: colorScheme.primary.withValues(alpha: 0.5)),
        const SizedBox(height: 20),
        Text(
          AppStrings.noHistory,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.noHistoryHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Center(
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.camera_alt),
            label: const Text(AppStrings.startFirstAnalysis),
          ),
        ),
      ],
    );
  }
}
