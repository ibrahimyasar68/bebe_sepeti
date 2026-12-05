import 'package:bebe_sepeti/core/utils/report_parser.dart';
import 'package:flutter_test/flutter_test.dart';

const _report = '''DURUM: DİKKAT
KATEGORİ: YİYECEK
ÖZET: Bu ürün bir meyve püresidir. Genel olarak güvenlidir ancak şeker içeriği yüksektir. 2 yaş altı için önerilmez. Alerjen içermez. Ölçülü tüketilmelidir.
🍎 ÜRÜN ADI: Meyve Püresi
📋 İÇİNDEKİLER: elma, şeker
👩 ANNE TAVSİYESİ: Ölçülü verin.
📊 GENEL DEĞERLENDİRME: Dikkatli tüketilmeli.

⚠️ Önemli Not: Bu rapor yapay zeka tarafından üretilmiştir.''';

void main() {
  test('ÖZET bölümü özet olarak ayrıştırılır', () {
    final parsed = parseReport(_report);
    expect(parsed.summaryText(), contains('meyve püresidir'));
    // Makine satırları özet metnine sızmamalı
    expect(parsed.summaryText(), isNot(contains('DURUM')));
    expect(parsed.summaryText(), isNot(contains('KATEGORİ')));
  });

  test('detailSections ÖZET içermez ama asıl bölümleri içerir', () {
    final parsed = parseReport(_report);
    final titles = parsed.detailSections.map((s) => s.title).toList();
    expect(titles.any((t) => t.contains('ÖZET')), isFalse);
    expect(titles.any((t) => t.contains('ÜRÜN ADI')), isTrue);
  });

  test('ÖZET yoksa GENEL DEĞERLENDİRME özete düşer', () {
    const noSummary = '''DURUM: GÜVENLİ
KATEGORİ: OYUNCAK
🧸 OYUNCAK TÜRÜ: Ahşap blok
📊 GENEL DEĞERLENDİRME: Bu oyuncak güvenlidir.''';
    final parsed = parseReport(noSummary);
    expect(parsed.summaryText(), contains('güvenlidir'));
  });

  test('paylaşım metni özet ve ayrıntıları içerir, makine satırları içermez', () {
    final text = buildShareableReport(_report);
    expect(text, contains('ÖZET'));
    expect(text, contains('AYRINTILAR'));
    expect(text, contains('Meyve Püresi'));
    expect(text, isNot(contains('DURUM:')));
    expect(text, isNot(contains('KATEGORİ:')));
  });

  test('stripEmojis emojileri kaldırır ama Türkçe metni korur', () {
    const input = '🍎 Ürün Adı: Meyve Püresi ⚠️ Dikkat';
    final out = stripEmojis(input);
    expect(out, contains('Ürün Adı: Meyve Püresi'));
    expect(out, contains('Dikkat'));
    // Yaygın emojiler temizlenmeli
    expect(out.contains('🍎'), isFalse);
    expect(out.contains('⚠'), isFalse);
  });
}
