import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/report_parser.dart';

/// Yapay zeka raporunun AYRINTILI görünümü: her bölüm ayrı kart.
/// Alerjen uyarısı ve genel değerlendirme öne çıkarılır; biçim
/// tanınamazsa metin tek kart olarak gösterilir.
class ReportSectionCard extends StatelessWidget {
  final String text;

  const ReportSectionCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final parsed = parseReport(text);
    final sections = parsed.sections;

    // Biçim hiç tanınamadıysa eski davranış: tek kart, düz metin
    if (sections.length < 2) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      );
    }

    bool isAlert(ReportSection s) => s.title.contains('ALERJEN UYARISI');
    bool isGeneral(ReportSection s) => s.title.contains('GENEL DEĞERLENDİRME');
    bool isShort(ReportSection s) => s.title.contains('ÖZET');

    final alert = sections.where(isAlert).toList();
    final general = sections.where(isGeneral).toList();
    // ÖZET ayrıntı görünümünde tekrar gösterilmez (özet ekranında var)
    final rest = sections
        .where((s) => !isAlert(s) && !isGeneral(s) && !isShort(s))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in alert) _AlertCard(section: s),
        for (final s in general) _GeneralCard(section: s),
        for (final s in rest) _SectionTile(section: s),
        if (parsed.disclaimer != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              parsed.disclaimer!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
          ),
      ],
    );
  }
}

/// 🚨 Alerjen uyarısını kırmızı vurgulu gösteren kart
class _AlertCard extends StatelessWidget {
  final ReportSection section;

  const _AlertCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return Card(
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
                  Text(
                    'Alerjen Uyarısı',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.dangerRed,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(section.body,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 📊 Genel değerlendirmeyi ana renkle vurgulayan kart
class _GeneralCard extends StatelessWidget {
  final ReportSection section;

  const _GeneralCard({required this.section});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📊 Genel Değerlendirme',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(section.body, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

/// Sıradan rapor bölümünü emoji + başlık + içerik düzeninde gösteren kart
class _SectionTile extends StatelessWidget {
  final ReportSection section;

  const _SectionTile({required this.section});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (section.emoji.isNotEmpty) ...[
              Text(section.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.title.isNotEmpty) ...[
                    Text(
                      reportTitleCase(section.title),
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(section.body, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
