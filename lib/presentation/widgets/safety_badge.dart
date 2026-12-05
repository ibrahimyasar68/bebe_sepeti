import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Güvenlik durumu seviyeleri
enum SafetyLevel { safe, warning, danger, unknown }

/// Rapor güvenlik durumunu gösteren rozet (✅ / ⚠️ / ❌ / ❓)
class SafetyBadge extends StatelessWidget {
  final SafetyLevel level;

  const SafetyBadge({super.key, required this.level});

  factory SafetyBadge.fromReportText(String text, {Key? key}) {
    return SafetyBadge(key: key, level: levelFromReportText(text));
  }

  /// Rapordaki makine-okunur "DURUM:" satırından güvenlik seviyesini çözer.
  /// Satır yoksa (eski kayıtlar) anahtar kelimelerden tahmin eder;
  /// hiçbir ipucu yoksa güvenli varsaymak yerine belirsiz döner.
  static SafetyLevel levelFromReportText(String text) {
    final durumMatch = RegExp(r'DURUM\s*:\s*(.+)').firstMatch(text);
    if (durumMatch != null) {
      return _levelFromKeywords(durumMatch.group(1)!) ?? SafetyLevel.unknown;
    }
    final legacy = _levelFromKeywords(text.toLowerCase()) ??
        (text.contains('❌')
            ? SafetyLevel.danger
            : text.contains('⚠️')
                ? SafetyLevel.warning
                : null);
    return legacy ?? SafetyLevel.unknown;
  }

  // Türkçe İ/i büyük-küçük dönüşümü güvenilir olmadığından
  // her iki yazım da açıkça denetlenir
  static SafetyLevel? _levelFromKeywords(String value) {
    if (value.contains('UYGUN DEĞİL') || value.contains('uygun değil')) {
      return SafetyLevel.danger;
    }
    if (value.contains('DİKKAT') ||
        value.contains('Dikkat') ||
        value.contains('dikkat')) {
      return SafetyLevel.warning;
    }
    if (value.contains('GÜVENLİ') ||
        value.contains('Güvenli') ||
        value.contains('güvenli')) {
      return SafetyLevel.safe;
    }
    if (value.contains('BELİRSİZ') ||
        value.contains('Belirsiz') ||
        value.contains('belirsiz')) {
      return SafetyLevel.unknown;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final (color, label, icon) = switch (level) {
      SafetyLevel.safe => (AppColors.safeGreen, 'Güvenli', Icons.check_circle),
      SafetyLevel.warning => (AppColors.warningOrange, 'Dikkat', Icons.warning_amber_rounded),
      SafetyLevel.danger => (AppColors.dangerRed, 'Uygun Değil', Icons.cancel),
      SafetyLevel.unknown => (AppColors.unknownGrey, 'Belirsiz', Icons.help_outline),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
