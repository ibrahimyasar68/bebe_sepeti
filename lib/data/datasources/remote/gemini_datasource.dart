import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failures.dart';

/// Google Gemini API ile görsel analizi yapan veri kaynağı
class GeminiDataSource {
  /// Yanıt gelmezse istek bu süre sonunda iptal edilir
  static const _timeout = Duration(seconds: 30);

  final GenerativeModel _model;

  GeminiDataSource()
      : _model = GenerativeModel(
          model: 'gemini-3.1-flash-lite',
          apiKey: const String.fromEnvironment('GEMINI_API_KEY'),
        );

  /// Verilen görsel baytlarını analiz eder ve Türkçe rapor metni döndürür.
  /// [knownAllergies] verilirse rapor bu alerjenlere özel olarak dikkat çeker;
  /// [childAgeYears] verilirse değerlendirme o yaşa göre yapılır.
  Future<String> analyzeImage(
    Uint8List imageBytes, {
    List<String> knownAllergies = const [],
    int? childAgeYears,
  }) async {
    try {
      final content = [
        Content.multi([
          DataPart('image/jpeg', imageBytes),
          TextPart(_buildPrompt(knownAllergies, childAgeYears)),
        ]),
      ];
      final response =
          await _model.generateContent(content).timeout(_timeout);
      final text = response.text;
      if (text == null || text.isEmpty) {
        throw const AnalysisFailure(AppStrings.errorAnalysis);
      }
      return '$text\n\n$_disclaimer';
    } on AnalysisFailure {
      rethrow;
    } on TimeoutException {
      throw const AnalysisFailure(AppStrings.errorTimeout);
    } on SocketException {
      throw const AnalysisFailure(AppStrings.errorNoInternet);
    } catch (e) {
      // Teknik ayrıntı kullanıcıya gösterilmez; ağ kaynaklıysa yine bağlantı
      // mesajı verilir
      final msg = e.toString().toLowerCase();
      if (msg.contains('socket') ||
          msg.contains('network') ||
          msg.contains('host lookup') ||
          msg.contains('connection')) {
        throw const AnalysisFailure(AppStrings.errorNoInternet);
      }
      throw const AnalysisFailure(AppStrings.errorAnalysis);
    }
  }

  static const String _disclaimer = '''
⚠️ Önemli Not: Bu rapor yapay zeka tarafından otomatik olarak üretilmiştir ve %100 doğruluk garantisi vermez. Çocuğunuzun sağlığı ve güvenliği bizim için de son derece önemli; tam da bu hassasiyetle, herhangi bir şüphe veya endişe durumunda lütfen bu raporu tek başına karar kaynağı olarak görmeyin ve bir doktor, beslenme uzmanı veya ilgili alandaki bir uzmana danışın. Sevdiklerinizin güvenliği, her zaman uzman görüşüyle birlikte en sağlam şekilde korunur.

Bizi tercih ettiğiniz için teşekkür ederiz. 🧸''';

  String _buildPrompt(List<String> knownAllergies, int? childAgeYears) {
    final ageLabel = childAgeYears == null
        ? null
        : childAgeYears == 0
            ? '1 yaşından küçük (bebek)'
            : '$childAgeYears yaşında';
    return '''
Sen 0–7 yaş arası çocukların güvenliğini değerlendiren uzman bir asistansın.
Sana gönderilen fotoğrafı dikkatlice analiz et ve nesnenin ne olduğunu belirle.
${ageLabel == null ? '' : '''

ÖNEMLİ: Bu değerlendirme $ageLabel bir çocuk içindir.
Tüm uygunluk, risk ve tavsiye değerlendirmelerini özellikle bu yaş için yap
ve raporda bu yaşa açıkça atıfta bulun (örn. "$ageLabel çocuğunuz için...").'''}

ZORUNLU KURAL: Raporun EN BİRİNCİ iki satırı, başka hiçbir şey eklemeden,
tam olarak şu biçimde olsun:
DURUM: [GÜVENLİ veya DİKKAT veya UYGUN DEĞİL veya BELİRSİZ]
KATEGORİ: [YİYECEK veya OYUNCAK veya ELBİSE veya KOZMETİK veya BİLİNMİYOR]
Ürünün güvenliğinden emin olamıyorsan ya da görselden nesne tespit
edilemiyorsa DURUM: BELİRSİZ yaz; asla emin olmadan GÜVENLİ yazma.

Bu iki satırdan hemen sonra, ebeveynin tek başına okuyacağı SADE bir özet ver.
Tam olarak şu biçimde, tek bir "ÖZET:" satırı olarak yaz:
ÖZET: [EN FAZLA 5 CÜMLE. Ürünün ne olduğunu, çocuk için güvenli olup
olmadığını ve varsa en önemli uyarı(lar)ı içeren, teknik olmayan, anlaşılır
bir özet. Madde işareti veya emoji kullanma, düz cümlelerle yaz.]

Ardından, aşağıda nesne türüne göre verilen AYRINTILI raporu yaz:
${knownAllergies.isEmpty ? '' : '''

ÖNEMLİ: Bu çocuğun bilinen alerjenleri şunlardır: ${knownAllergies.join(', ')}.
Eğer üründe bu alerjenlerden biri veya türevi tespit edilirse, raporun en başına
"🚨 ALERJEN UYARISI: [hangi alerjen tespit edildi]" şeklinde özel ve net bir
uyarı ekle. Bu uyarıyı normal ALERJENLER/ALERJİ POTANSİYELİ satırından ayrı,
göze çok çarpan bir şekilde en üstte ver.'''}

Eğer YİYECEK ise:
🍎 ÜRÜN ADI: [ürün adı]
📋 İÇİNDEKİLER: [tespit edebildiğin içindekiler]
🔥 KALORİ: [tahmini kalori/porsiyon]
✅ UYGUNLUK: [Güvenli / Dikkat / Uygun Değil]
⚠️ ALERJENLER: [gluten, süt, yumurta, fındık, soya vb.]
🚫 ZARARLI KATKILAR: [E-kodları, koruyucular, renklendiriciler]
👩 ANNE TAVSİYESİ: [ne yapmalı]

Eğer OYUNCAK ise:
🧸 OYUNCAK TÜRÜ: [açıklama]
👶 UYGUN YAŞ: [yaş aralığı]
⚠️ BOĞULMA RİSKİ: [Var / Yok / Dikkat]
🔬 MALZEME GÜVENLİĞİ: [plastik türü, BPA, ftalat vb.]
🏷️ GÜVENLİK STANDARDI: [CE/EN-71 değerlendirmesi]
⭐ GÜVENLİK PUANI: [1-10]
👩 ANNE TAVSİYESİ: [ne yapmalı]

Eğer ELBİSE ise:
👗 KUMAŞ TÜRÜ: [pamuk, polyester, yün vb. ve oranları]
🌿 CİLT UYGUNLUĞU: [bebek/çocuk derisi için değerlendirme]
⚠️ KİMYASAL RİSK: [formaldehit, zararlı boya riski]
🧺 BAKIM TAVSİYESİ: [yıkama ve bakım önerileri]
🤧 ALERJİ POTANSİYELİ: [Düşük / Orta / Yüksek]
👩 ANNE TAVSİYESİ: [ne yapmalı]

Eğer KOZMETİK/BAKIM ÜRÜNÜ ise (krem, şampuan, losyon, sabun, güneş kremi vb.):
🧴 ÜRÜN TÜRÜ: [açıklama]
👶 UYGUN YAŞ: [yaş aralığı]
🧪 İÇERİK ANALİZİ: [tespit edebildiğin temel içerikler]
⚠️ ZARARLI MADDELER: [paraben, sülfat, parfüm, alkol, boya vb.]
🤧 ALERJİ/TAHRİŞ RİSKİ: [Düşük / Orta / Yüksek]
✅ UYGUNLUK: [Güvenli / Dikkat / Uygun Değil]
👩 ANNE TAVSİYESİ: [ne yapmalı]

Her raporu şu özet ile bitir:
📊 GENEL DEĞERLENDİRME: [1-2 cümlelik net özet]

Eğer görselden nesne türü tespit edilemiyorsa bunu açıkça belirt.
Yanıtın tamamen Türkçe olsun. Maddeler halinde, emoji'li ve anlaşılır yaz.
''';
  }
}
