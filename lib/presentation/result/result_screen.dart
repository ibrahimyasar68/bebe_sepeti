import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/report_parser.dart';
import '../../domain/entities/analysis_report.dart';
import '../widgets/report_section_card.dart';
import '../widgets/safety_badge.dart';
import 'result_provider.dart';

/// Yapay zeka analiz raporunu gösteren ekran.
/// Varsayılan olarak sade özet gösterilir; "Ayrıntılar" ile tam rapora,
/// "Özet" ile geri dönülür.
class ResultScreen extends ConsumerStatefulWidget {
  final AnalysisReport report;

  const ResultScreen({super.key, required this.report});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _showDetails = false;

  AnalysisReport get report => widget.report;

  Future<void> _savePdf() async {
    final path = await ref.read(resultActionsProvider.notifier).savePdf(report);
    if (!mounted) return;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorGeneric)),
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(AppStrings.pdfSaved,
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: const Text(AppStrings.open),
              onTap: () {
                Navigator.of(sheetContext).pop();
                OpenFilex.open(path);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text(AppStrings.share),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Share.shareXFiles([XFile(path)]);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Raporu özet+ayrıntı biçiminde, ekrandakiyle aynı düzende paylaşır
  Future<void> _share() async {
    final text = buildShareableReport(report.reportText);
    final imageFile = File(report.imagePath);
    if (await imageFile.exists()) {
      await Share.shareXFiles([XFile(report.imagePath)], text: text);
    } else {
      await Share.share(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionsState = ref.watch(resultActionsProvider);
    final isSpeaking = ref.watch(ttsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Güvenlik Raporu'),
        actions: [
          IconButton(
            icon: Icon(isSpeaking ? Icons.stop_circle : Icons.volume_up),
            tooltip: isSpeaking ? 'Okumayı durdur' : 'Raporu sesli oku',
            onPressed: () {
              // Sesli okuma her zaman özeti değil, o an görünen içeriği okur
              final parsed = parseReport(report.reportText);
              final toRead = _showDetails
                  ? report.reportText
                  : parsed.summaryText();
              ref.read(ttsProvider.notifier).toggle(toRead);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'report-img-${report.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(report.imagePath),
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 220,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported, size: 48),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SafetyBadge.fromReportText(report.reportText),
            const SizedBox(height: 12),

            // Özet <-> Ayrıntı geçişli içerik
            if (_showDetails) ...[
              ReportSectionCard(text: report.reportText),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showDetails = false),
                icon: const Icon(Icons.unfold_less),
                label: const Text(AppStrings.showSummary),
              ),
            ] else ...[
              _ReportSummary(text: report.reportText),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showDetails = true),
                icon: const Icon(Icons.unfold_more),
                label: const Text(AppStrings.showDetails),
              ),
            ],

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: actionsState.isLoading ? null : _savePdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text(AppStrings.savePdf),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.share),
                    label: const Text(AppStrings.share),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.go('/camera'),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Yeni Fotoğraf Çek'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Raporun sade ÖZET görünümü: alerjen uyarısı + 5 cümlelik özet
class _ReportSummary extends StatelessWidget {
  final String text;

  const _ReportSummary({required this.text});

  @override
  Widget build(BuildContext context) {
    final parsed = parseReport(text);
    final alert = parsed.allergenAlert;
    final summary = parsed.summaryText();
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (alert != null && alert.body.trim().isNotEmpty) ...[
          Card(
            color: AppColors.dangerRed.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.dangerRed, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.emergency, color: AppColors.dangerRed),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Alerjen Uyarısı',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: AppColors.dangerRed,
                                  fontWeight: FontWeight.w700,
                                )),
                        const SizedBox(height: 4),
                        Text(alert.body,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        Card(
          color: colorScheme.primary.withValues(alpha: 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.summarize, color: colorScheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Özet',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            )),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
