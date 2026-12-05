import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Uygulamanın amacını, kullanımını ve geliştiricisini anlatan bilgi ekranı
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hakkında')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/icon/app_icon_source.png',
              width: 96,
              height: 96,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'BebeSepeti',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Amacımız',
            body:
                '0–7 yaş arası çocuğu olan ebeveynlerin, market veya evde '
                'karşılaştıkları yiyecek, oyuncak, elbise ve kozmetik/bakım '
                'ürünlerinin çocukları için güvenli olup olmadığını saniyeler '
                'içinde öğrenmelerini sağlamak. Tek yapmanız gereken ürünün '
                'fotoğrafını çekmek; yapay zeka, içerik ve risklere dair '
                'anlaşılır bir Türkçe rapor hazırlar.',
          ),
          const _Section(
            title: 'Nasıl kullanılır?',
            body:
                '1. Alttaki menüden "Kamera" sekmesinde ürünün fotoğrafını '
                'çekin veya galeriden seçin. Küçük yazılı etiketler için '
                'iki parmakla yakınlaştırabilir, flaşı açabilirsiniz.\n'
                '2. Önizlemeyi onaylayıp "İncele" butonuna basın.\n'
                '3. Birkaç saniye içinde bölümlere ayrılmış güvenlik raporunu '
                'görün. Rapordaki rozet ürünün genel durumunu gösterir: '
                'Güvenli, Dikkat, Uygun Değil veya Belirsiz.\n'
                '4. Raporu sesli dinleyebilir, PDF olarak kaydedebilir veya '
                'fotoğrafıyla birlikte paylaşabilirsiniz.\n'
                '5. "Profil" sekmesinden çocuğunuzun yaşını ve bilinen '
                'alerjenlerini bir kez girin; sonraki tüm raporlar yaşına '
                'göre kişiselleşir ve alerjen tespit edilirse özel olarak '
                'uyarılırsınız.\n'
                '6. "Geçmiş" sekmesinde eski raporlarınız tarihe göre '
                'gruplanır; bir raporu sola kaydırarak silebilir, listeyi '
                'aşağı çekerek yenileyebilirsiniz.',
          ),
          const _Section(
            title: 'Önemli not',
            body:
                'Uygulama yapay zeka tabanlıdır ve sunduğu değerlendirmeler '
                '%100 doğruluk garantisi taşımaz. Şüphe veya endişe '
                'durumunda lütfen bir uzmana danışın.',
          ),
          const _Section(
            title: 'Geliştirici',
            body:
                'BebeSepeti, İY Labs tarafından ebeveynlerin gönlünde yer '
                'edinmek amacıyla sevgiyle geliştirilmiştir.',
          ),
          const SizedBox(height: 12),
          const Text(
            'İY Labs © 2026',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              if (info == null) return const SizedBox.shrink();
              return Text(
                'Sürüm ${info.version} (${info.buildNumber})',
                style: Theme.of(context).textTheme.bodySmall,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}
