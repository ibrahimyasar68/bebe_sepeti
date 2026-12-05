/// Rapor metninden ayrıştırılan tek bir bölüm (emoji + başlık + içerik)
class ReportSection {
  final String emoji;
  final String title;
  String body;

  ReportSection({required this.emoji, required this.title, required this.body});
}

/// Ayrıştırılmış rapor: bölümler + sorumluluk notu, özet/uyarı erişimleriyle
class ParsedReport {
  final List<ReportSection> sections;
  final String? disclaimer;

  const ParsedReport(this.sections, this.disclaimer);

  ReportSection? get allergenAlert => _find('ALERJEN UYARISI');
  ReportSection? get shortSummary => _find('ÖZET');
  ReportSection? get generalAssessment => _find('GENEL DEĞERLENDİRME');

  /// Özet ve alerjen uyarısı dışındaki asıl içerik bölümleri
  List<ReportSection> get detailSections => sections
      .where((s) =>
          !s.title.contains('ALERJEN UYARISI') && !s.title.contains('ÖZET'))
      .toList();

  ReportSection? _find(String key) {
    for (final s in sections) {
      if (s.title.contains(key)) return s;
    }
    return null;
  }

  /// Özet metni: önce ÖZET, yoksa GENEL DEĞERLENDİRME, o da yoksa
  /// içerikten üretilen ilk birkaç cümle
  String summaryText() {
    final s = shortSummary ?? generalAssessment;
    if (s != null && s.body.trim().isNotEmpty) return s.body.trim();
    return _firstSentences(_plainBody(), 5);
  }

  /// Makine satırları ve dipnot çıkarılmış düz metin
  String _plainBody() {
    return detailSections
        .where((s) => s.title != 'GENEL DEĞERLENDİRME')
        .map((s) => s.body)
        .where((b) => b.trim().isNotEmpty)
        .join(' ');
  }

  static String _firstSentences(String text, int count) {
    final parts = text.split(RegExp(r'(?<=[.!?])\s+'));
    if (parts.length <= count) return text.trim();
    return '${parts.take(count).join(' ').trim()} ...';
  }
}

/// "🍎 ÜRÜN ADI: değer" biçimindeki başlık satırlarını yakalar
final _headerPattern = RegExp(
  r'^\s*([^\sA-Za-z0-9ÇĞİÖŞÜçğıöşü]{1,8})?\s*([A-ZÇĞİÖŞÜ][A-ZÇĞİÖŞÜ0-9 /\-]{1,40})\s*:\s*(.*)$',
);

const _disclaimerMarker = 'Önemli Not:';

/// Ham rapor metnini bölümlere ayırır. DURUM/KATEGORİ makine satırları atılır.
ParsedReport parseReport(String raw) {
  String body = raw;
  String? disclaimer;
  final markerIndex = raw.indexOf(_disclaimerMarker);
  if (markerIndex > 0) {
    final lineStart = raw.lastIndexOf('\n', markerIndex) + 1;
    disclaimer = raw.substring(lineStart).trim();
    body = raw.substring(0, lineStart);
  }

  final sections = <ReportSection>[];
  for (final line in body.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    if (trimmed.startsWith('DURUM') || trimmed.startsWith('KATEGORİ')) {
      continue;
    }

    final match = _headerPattern.firstMatch(trimmed);
    if (match != null) {
      sections.add(ReportSection(
        emoji: (match.group(1) ?? '').trim(),
        title: match.group(2)!.trim(),
        body: match.group(3)!.trim(),
      ));
    } else if (sections.isNotEmpty) {
      final s = sections.last;
      s.body = s.body.isEmpty ? trimmed : '${s.body}\n$trimmed';
    } else {
      sections.add(ReportSection(emoji: '', title: '', body: trimmed));
    }
  }
  return ParsedReport(sections, disclaimer);
}

/// Emoji ve sembolleri metinden temizler; PDF gibi emoji fontu olmayan
/// çıktılar için düz Türkçe metin bırakır. Satır başı boşlukları ve
/// tekrar eden boşluklar sadeleştirilir.
final _emojiPattern = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2190}-\u{21FF}\u{2B00}-\u{2BFF}\u{2300}-\u{23FF}\u{FE0F}\u{200D}\u{20E3}]',
  unicode: true,
);

String stripEmojis(String s) {
  return s
      .replaceAll(_emojiPattern, '')
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r' {2,}'), ' ').trim())
      .join('\n');
}

/// "ANNE TAVSİYESİ" → "Anne Tavsiyesi"
String reportTitleCase(String upper) {
  return upper
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0] + _lowerTr(w.substring(1)))
      .join(' ');
}

String _lowerTr(String s) =>
    s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

/// Paylaşım ve PDF için özet + ayrıntıları aynı düzende üreten metin.
/// Ekranda gösterilenle tutarlı olması için tek kaynaktan türetilir.
/// [includeHeader] false ise "BebeSepeti Güvenlik Raporu" başlığı eklenmez
/// (PDF'te başlık zaten ayrı gösterildiğinden).
String buildShareableReport(String raw, {bool includeHeader = true}) {
  final parsed = parseReport(raw);
  final buffer =
      StringBuffer(includeHeader ? 'BebeSepeti Güvenlik Raporu\n' : '');

  final alert = parsed.allergenAlert;
  if (alert != null && alert.body.trim().isNotEmpty) {
    buffer.write('\n🚨 ALERJEN UYARISI: ${alert.body.trim()}\n');
  }

  buffer.write('\n📋 ÖZET\n${parsed.summaryText()}\n');

  final details = parsed.detailSections
      .where((s) => s.title.isNotEmpty && s.body.trim().isNotEmpty);
  if (details.isNotEmpty) {
    buffer.write('\n— AYRINTILAR —\n');
    for (final s in details) {
      final prefix = s.emoji.isNotEmpty ? '${s.emoji} ' : '';
      buffer.write('\n$prefix${reportTitleCase(s.title)}: ${s.body.trim()}');
    }
    buffer.write('\n');
  }

  if (parsed.disclaimer != null) {
    buffer.write('\n${parsed.disclaimer}');
  }
  return buffer.toString();
}
