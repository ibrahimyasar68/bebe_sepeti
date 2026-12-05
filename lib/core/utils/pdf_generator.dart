import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/analysis_report.dart';
import 'date_formatter.dart';
import 'report_parser.dart';

/// Analiz raporundan PDF dosyası oluşturan yardımcı sınıf
class PdfGenerator {
  PdfGenerator._();

  static Future<File> generateReportPdf(AnalysisReport report) async {
    // Varsayılan Helvetica Türkçe karakterleri (ğ, ş, İ, ı) bozuk basar;
    // Unicode kapsamlı DejaVu Sans gömülür.
    final regular =
        pw.Font.ttf(await rootBundle.load('assets/fonts/DejaVuSans.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/DejaVuSans-Bold.ttf'));
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);

    // Emoji fontu gömülmediğinden PDF metninden emojiler temizlenir
    final body =
        stripEmojis(buildShareableReport(report.reportText, includeHeader: false));

    final pdf = pw.Document(theme: theme);
    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'BebeSepeti Güvenlik Raporu',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text(body, style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 12),
          pw.Text(
            'Tarih: ${ReportDateFormatter.full(report.createdAt)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/rapor_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
