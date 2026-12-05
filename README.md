# BebeSepeti 🧸

0–7 yaş arası çocuğu olan anneler için, kamera üzerinden çekilen oyuncak, yiyecek
veya elbise fotoğraflarını yapay zeka (Google Gemini) ile analiz edip Türkçe
güvenlik raporu sunan Flutter uygulaması.

## Özellikler

- 📷 Kamera ile fotoğraf çekme veya galeriden seçme
- 🤖 Gemini 3.1 Flash Lite ile anında görsel analiz
- 🍎 Yiyecek, 🧸 oyuncak ve 👗 elbise için ayrı, ayrıntılı raporlar
- ✅⚠️❌ Güvenlik rozetleri
- 📄 Raporu PDF olarak kaydetme ve paylaşma
- 🕘 Geçmiş raporları SQLite (Drift) ile saklama ve listeleme

## Mimari

Proje Clean Architecture katmanlarına göre düzenlenmiştir:

```
lib/
├── core/          # Sabitler, tema, hata sınıfları, yardımcı fonksiyonlar
├── data/          # Gemini API, Drift veritabanı, modeller, repository implementasyonu
├── domain/        # Saf domain modelleri, repository sözleşmesi, use case'ler
└── presentation/  # Riverpod provider'ları ve ekranlar (kamera, önizleme, sonuç, geçmiş)
```

## Kurulum

1. Flutter SDK kurulu olduğundan emin olun ([flutter.dev](https://flutter.dev))
2. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
3. Drift ve Riverpod için kod üretimini çalıştırın:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Google AI Studio'dan ücretsiz bir Gemini API anahtarı alın:
   https://aistudio.google.com/apikey
5. Proje köküne bir `.env` dosyası oluşturun (örnek için `.env.example`'a bakın):
   ```bash
   cp .env.example .env
   # .env dosyasını açıp GEMINI_API_KEY=senin_anahtarin satırını düzenleyin
   ```
6. Uygulamayı `.env` dosyasından okuyarak çalıştırın:
   ```bash
   flutter run --dart-define-from-file=.env
   ```
   Aynı yöntem `flutter build apk --dart-define-from-file=.env` için de geçerlidir.

> `.env` dosyası `.gitignore` içinde olduğundan repoya gitmez. API anahtarını
> asla kaynak koduna doğrudan yazmayın veya commit etmeyin.
>
> Tek seferlik komut satırı kullanımı isterseniz alternatif olarak:
> `flutter run --dart-define=GEMINI_API_KEY=senin_api_anahtarin`

## Testleri çalıştırma

```bash
flutter test
```

## Gemini ücretsiz kullanım limitleri (Gemini 3.1 Flash Lite)

- Günlük 1500 istek
- Dakikada 15 istek
- Ev kullanımı için fazlasıyla yeterli

## Android izinleri

`android/app/src/main/AndroidManifest.xml` içinde kamera, internet ve galeri
erişimi için gerekli izinler tanımlıdır. `minSdkVersion 21`, `targetSdkVersion 34`.
