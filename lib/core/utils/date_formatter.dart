import 'package:intl/intl.dart';

/// Rapor tarihlerini Türkçe ve okunur biçimde gösteren yardımcı sınıf
class ReportDateFormatter {
  ReportDateFormatter._();

  /// Örn. "2 Temmuz 2026, 14:23"
  static String full(DateTime date) =>
      DateFormat('d MMMM y, HH:mm', 'tr_TR').format(date);

  /// Örn. "14:23"
  static String time(DateTime date) => DateFormat('HH:mm').format(date);

  /// Geçmiş listesi grup başlığı: "Bugün", "Dün" veya "28 Haziran 2026"
  static String groupLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day == today) return 'Bugün';
    if (day == today.subtract(const Duration(days: 1))) return 'Dün';
    return DateFormat('d MMMM y', 'tr_TR').format(date);
  }
}
