# BebeSepeti — Devam Notu

**Son güncelleme:** 2026-12-05
**Proje:** `/Users/ibrahimyasar/Desktop/bebeSepeti`
**Stack:** Flutter 3.47.9 · Clean Architecture · Riverpod · go_router · Drift · Gemini (`google_generative_ai`)
**Platformlar:** Android (Play'de) · iOS (hazır, henüz yayınlanmadı)

---

## ⚠️ ÖNCE BUNA BAK

**Play incelemesi 2026-08-24'te gönderildi, bugün 2026-12-05 — sonuç bu notta kayıtlı değil.**
Play Console'u açıp kapalı test sürümünün onaylanıp onaylanmadığını teyit et ve bu bölümü güncelle.

---

## Kimlik / Build bilgileri (kritik)

| | |
|---|---|
| **applicationId / iOS bundle id** | `com.iylabs.bebesepeti` — YAYINDAN SONRA DEĞİŞMEZ |
| **Uygulama adı** | BebeSepeti |
| **versionName / versionCode** | 1.0.0 / **2** (`pubspec.yaml` → `1.0.0+2`) |
| **Android izinleri** | yalnız `CAMERA` + `INTERNET` |
| **iOS izinleri** | kamera + fotoğraf (Info.plist'te Türkçe açıklamalar) |
| **Keystore** | `~/keyStore/bebeSepeti-upload-keystore.jks`, alias `upload` |
| **SHA-1** | `F1:C8:6C:71:29:1A:C0:4B:1A:2F:0B:F7:42:31:2D:E2:FC:AE:8E:A1` |

> **ŞİFRE + JKS KAYBOLURSA UYGULAMA BİR DAHA GÜNCELLENEMEZ.** Keystore ve
> `android/key.properties` depoya dahil DEĞİLDİR, yalnızca bu makinede.

### Build komutları
```bash
# Release AAB (Play'e yüklenecek)
flutter build appbundle --release --dart-define-from-file=.env

# Debug APK (cihaz testi)
flutter build apk --debug --dart-define-from-file=.env

# Emülatörde çalıştır
flutter emulators --launch Pixel_6
flutter run -d emulator-5554 --dart-define-from-file=.env

# iOS simülatöründe çalıştır
flutter run -d "iPhone 17" --dart-define-from-file=.env
```
- Yüklenecek AAB: `build/app/outputs/bundle/release/app-release.aab`
- İmza doğrulama: `jarsigner -verify <aab>` → "jar verified"

---

## Depo

- **GitHub:** `github.com/ibrahimyasar68/bebe_sepeti`
- Aynı depo kökündeki `index.html`, gizlilik politikasını GitHub Pages ile yayınlıyor:
  **https://ibrahimyasar68.github.io/bebe_sepeti/** — bu dosyayı silme veya taşıma, site kırılır.
- `.gitignore` ile hariç tutulanlar: `.env`, `android/key.properties`, `*.jks`, `build/`, `.dart_tool/`

---

## Play Console durumu (2026-08-24 itibarıyla)

Tüm zorunlu görevler tamamlanmış ve kapalı test sürümü incelemeye gönderilmişti:

- ✅ Uygulama oluşturuldu (BebeSepeti, Türkçe, Ücretsiz)
- ✅ Veri güvenliği: Fotoğraflar (Toplandı + Paylaşıldı), amaç "Uygulama işlevselliği", aktarımda şifreleme = Evet
- ✅ Kategori: Ebeveynlik · etiketler: Bebek bakımı, Ebeveynlik
- ✅ İçerik derecelendirmesi: Herkes / PEGI 3 / 3+
- ✅ Hedef kitle: 18+, "çocuklara yönelik" = Hayır (Families kapsamı dışında)
- ✅ İletişim e-postası, web sitesi alanı, App content görevleri (reklam yok / haber değil / devlet değil)
- ✅ Store listing: metinler + ikon + feature graphic + 5 ekran görüntüsü
- ✅ Kapalı test → test eden listesi
- 🕒 **İncelemeye gönderildi — SONUÇ TEYİT EDİLMELİ (yukarıdaki uyarıya bak)**

### Onaylandıysa
1. Kapalı test linkini test edenlere gönder, cihazda gerçek kurulumu doğrula
2. Production track'e yükselt
3. Yeni sürümde versionCode'u artır (`1.0.0+2` → `1.0.1+3`)

### Reddedildiyse
Gerekçe e-postada ve Console'da "Policy status" altında yazar. Olası başlıklar:
Data safety–davranış uyuşmazlığı, gizlilik politikası içeriği, AI/sağlık iddiası
(tam açıklamadaki "ÖNEMLİ UYARI" bölümü bunu karşılamak için eklendi).

---

## Bekleyen: Play'e bir sonraki yükleme

Yayındaki v2'den sonra düzeltilen ve **henüz Play'e gitmemiş** değişiklikler var:

1. **Açık tema başlık rengi hatası** — `app_theme.dart` içinde açık temada `titleLarge`/`titleMedium`
   için renk tanımlı değildi; krem zeminde görünmez beyaz çıkıyorlardı. Etkilenen ekran:
   boş geçmiş başlığı ("Henüz kaydedilmiş bir rapor yok."). **Yayındaki sürümde bu hata var.**
2. Toolchain yükseltmesi (aşağıda)
3. Proje temizliği — 6 kullanılmayan bağımlılık kaldırıldı

Yüklerken `pubspec.yaml`'da **versionCode artırılmalı**.

---

## Toolchain (2026-11-26'da yükseltildi)

Flutter 3.47.9 eski Android araçlarını reddediyordu; üçü zincirleme yükseltildi:

| | Eski | Yeni |
|---|---|---|
| Gradle (`android/gradle/wrapper/gradle-wrapper.properties`) | 8.12 | **8.14** |
| AGP (`android/settings.gradle.kts`) | 8.9.1 | **8.11.1** |
| Kotlin (`android/settings.gradle.kts`) | 2.1.0 | **2.2.20** |

Flutter ileride Gradle 9.1 / AGP 9.0.1 / Kotlin 2.3.20 isteyecek — şu an **sadece uyarı**, hata değil.
AGP 9'a geçiş `android.newDsl` kırıcı değişikliği içerdiği için ayrı bir iş.

Release AAB bu kombinasyonla derlendi ve `jarsigner` ile doğrulandı (66.5 MB — Flutter
yükseltmesiyle 52 MB'den büyüdü).

---

## iOS desteği (2026-12-02'de eklendi)

Proje Android-only'di, `ios/` klasörü hiç yoktu. iPhone 17 simülatöründe üç sekme de doğrulandı.

- Bundle id Android ile aynı · deployment target **iOS 15.0**
- Info.plist: görünen ad BebeSepeti, Türkçe kamera + fotoğraf izin açıklamaları, tr/en yerelleştirme
- Podfile `post_install`: `permission_handler` için yalnızca `PERMISSION_CAMERA` ve
  `PERMISSION_PHOTOS` derleniyor — yapılmazsa App Store kullanılmayan izinler için uyarı verir
- iOS ikonları ve native açılış ekranı üretildi
- Kodda hiç `Platform.is` dallanması yok, ortak kod olduğu gibi çalıştı
- İmzasız release derlemesi başarılı: `flutter build ios --release --no-codesign` → 27.5 MB

⚠️ **Simülatörde kamera donanımı yok** — uygulama doğru şekilde "Kamera bulunamadı / Galeriden Seç"
ekranına düşüyor. **Gerçek kamera → Gemini → rapor akışı yalnızca fiziksel iPhone'da test edilebilir
ve henüz test edilmedi.**

### App Store için kalanlar
1. Apple Developer Program üyeliği (yıllık ücretli)
2. Xcode'da signing team + provisioning profile
3. App Store Connect'te uygulama kaydı
4. iPhone ekran görüntüleri (Play'dekiler boyut olarak uymuyor)
5. Gizlilik "Nutrition Label" formu (Data safety'nin Apple karşılığı)

---

## Proje temizliği (2026-12-05)

Klasör **3.9 GB → 27 MB**. Sonrasında `flutter analyze` temiz, 22 test geçiyor, debug APK derlendi.

**Kaldırılan kullanılmayan bağımlılıklar:** `printing`, `dio`, `image`, `riverpod_annotation`,
`riverpod_generator`, `cupertino_icons` — hiçbiri `lib/` veya `test/` içinde import edilmiyordu.

**Silinen ölü kod:** `lib/data/models/gemini_response_model.dart`, `gemini_request_model.dart`

**Silinen dosyalar:** `play_store/index.html` (gizlilik-politikasi.html'in birebir kopyasıydı),
`play_store/final_0.png` (splash karesi, mağaza görseli olamaz), `.DS_Store`,
`android/.gradle/8.12` (yükseltilen eski Gradle sürümünün artığı)

> 🚫 **`sqlite3_flutter_libs` import edilmiyor ama ASLA SİLİNMEMELİ.** Veritabanı
> `NativeDatabase` kullanıyor (`lib/data/datasources/local/app_database.dart:34`) ve native
> sqlite3 kitaplığını bu paket sağlıyor. Silinirse uygulama çalışma anında veritabanını açamaz.

**Güvenlik düzeltmesi:** `.env.example` dosyası `.env` ile aynı **canlı Gemini API anahtarını**
içeriyordu ve `.gitignore` yalnızca `.env`'i kapsıyordu — depoya push edilseydi anahtar herkese
açık olacaktı. Dosya yer tutucu metinle değiştirildi. (Anahtar zaten APK'ya gömülü olduğu için
uzun vadeli çözüm hâlâ backend proxy.)

---

## API anahtarı

- Gemini API Key, GCP projesi "bebesepeti", service-account'a bağlı
- **API restriction = yalnız Gemini API.** Application restriction = None bırakıldı; çünkü
  `google_generative_ai` Dart SDK'sı `X-Android-Package`/`X-Android-Cert` başlıklarını
  göndermiyor → Android kısıtlaması 403 verir, uygulama bozulur
- **Ücretsiz katman, billing bağlı değil → para riski yok.** Sızıntı riski = kota tükenir, uygulama geçici durur
- Gerçek çözüm: backend proxy (anahtarı istemciden tamamen çıkarmak)

---

## Play varlıkları (`play_store/`)

| Dosya | İçerik |
|---|---|
| `ic_play_512.png` | 512×512 mağaza ikonu |
| `feature_graphic_1024x500.png` | Öne çıkan görsel |
| `final_1.png` | Kamera ekranı — ⚠️ **ESKİ metni gösteriyor** |
| `final_2.png` | Güvenlik Raporu — Güvenli (şeftali) |
| `final_3.png` | Güvenlik Raporu — Dikkat (yumurta) |
| `final_4.png` | Geçmiş Raporlar + arama/filtre |
| `final_5.png` | Çocuk Profili (yaş + alerjenler) |
| `magaza-metinleri.md` | Uygulama adı, kısa ve tam açıklama |
| `gizlilik-politikasi.html` | Yayındaki politikanın kaynağı (Pages'te `index.html` olarak) |
| `make_feature_graphic.py` | Feature graphic'i üreten script |

⚠️ `final_1.png` ekranda **"Etiketi yakından ve net çekin"** yazıyor; koddaki güncel metin
`lib/presentation/camera/camera_screen.dart:209` → **"Fotoğrafı uygun şekilde ve net çekin"**.
Bir sonraki store listing güncellemesinde bu kare yenilenmeli.

---

## Sıradaki işler

**Yakın vadeli**
- [ ] Play inceleme sonucunu teyit et
- [ ] Tema hatası düzeltmesini yeni versionCode ile Play'e gönder
- [ ] `final_1.png` ekran görüntüsünü güncel metinle yeniden çek
- [ ] Fiziksel iPhone'da gerçek kamera akışını test et

**Yol haritası**
- [ ] Çoklu çocuk profili
- [ ] Barkod / recall sorgusu (daha önce denendi, güvenilirlik sorunları yüzünden geri alındı)
- [ ] Offline analiz kuyruğu
- [ ] Backend proxy — Gemini anahtarını istemciden çıkar
