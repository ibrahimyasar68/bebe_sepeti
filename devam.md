# BebeSepeti — Google Play Yayın Devam Notu (2026-08-24)

Proje: `/Users/ibrahimyasar/Desktop/bebeSepeti`
Stack: Flutter · Clean Arch · Riverpod · go_router · Drift · Gemini (`google_generative_ai`)

---

## Kimlik / Build bilgileri (kritik)
- **Paket adı (applicationId):** `com.iylabs.bebesepeti` — YAYINDAN SONRA DEĞİŞMEZ
- **Uygulama adı:** BebeSepeti
- **versionName / versionCode:** 1.0.0 / **2** (pubspec `1.0.0+2`)
- **İzinler:** yalnız `CAMERA` + `INTERNET` (mikrofon, video/ses, foto/medya izinleri kaldırıldı)
- **Keystore:** `~/keyStore/bebeSepeti-upload-keystore.jks` (2026-11'de taşındı, `key.properties` güncellendi), alias `upload`, `android/key.properties` dolu — **ŞİFRE + JKS KAYBOLURSA UYGULAMA GÜNCELLENEMEZ**
- **SHA-1:** `F1:C8:6C:71:29:1A:C0:4B:1A:2F:0B:F7:42:31:2D:E2:FC:AE:8E:A1`

### Build komutları
```bash
# Release AAB (Play'e yüklenecek)
flutter build appbundle --release --dart-define-from-file=.env
# Debug APK (cihaz testi)
flutter build apk --debug --dart-define-from-file=.env
```
- **Yüklenecek AAB:** `build/app/outputs/bundle/release/app-release.aab`
- İmza doğrulama: `jarsigner -verify <aab>` → "jar verified"

---

## Bu oturumda yapılanlar (kod + hazırlık) ✅
- Release AAB derleniyor (eski AAPT `lStar` hatası compileSdk 36 ile çözülmüş)
- Release imzalama config + keystore oluşturuldu ve doğrulandı
- Paket adı `com.bebesepeti.bebe_sepeti` → `com.iylabs.bebesepeti`
- Uygulama adı `bebe_sepeti` → `BebeSepeti`
- Gereksiz izinler kaldırıldı: `RECORD_AUDIO`, `READ_MEDIA_VIDEO/AUDIO`, `READ_MEDIA_IMAGES`
  (image_picker Android sistem Foto Seçici'sini kullanıyor → izin gerekmez; test edildi)
- **Geçmiş yenileme bug'ı düzeltildi** (`preview_provider.dart` → kayıt sonrası `invalidate`)
- Kamera ipucu metni: "Etiketi yakından..." → "Fotoğrafı uygun şekilde ve net çekin"
- Gerçek telefon (SM-A720F, Android 8) + emülatörde doğrulandı

## Play varlıkları (hepsi `play_store/` klasöründe) ✅
- `ic_play_512.png` (512×512 ikon)
- `feature_graphic_1024x500.png`
- Ekran görüntüleri: `final_1_kamera` / `final_2_rapor_guvenli` / `final_3_rapor_dikkat` / `final_4_gecmis` / `final_5_profil`
- `magaza-metinleri.md` (app adı + kısa/tam açıklama)
- `data-safety-formu.md`
- Gizlilik politikası (CANLI): **https://ibrahimyasar68.github.io/bebe_sepeti/**

## API anahtarı
- Gemini API Key, GCP projesi "bebesepeti", service-account'a bağlı
- **API restriction = yalnız Gemini API** (yapıldı) · Application restriction = None (Dart SDK Android kısıtlamasını bozar)
- **ÜCRETSİZ katman, billing yok → para riski YOK.** Gerçek çözüm ileride backend proxy.

---

## Play Console durumu — ✅ TAMAMLANDI, İNCELEMEDE (2026-08-24)
- ✅ Uygulama oluşturuldu (BebeSepeti, Türkçe, Ücretsiz)
- ✅ **Veri güvenliği:** Fotoğraflar (Toplandı+Paylaşıldı), amaç "Uygulama işlevselliği", aktarımda şifreleme = Evet, kısa süreli = Hayır
- ✅ **Uygulama kategorisi:** Ebeveynlik · etiketler: Bebek bakımı, Ebeveynlik
- ✅ **Finansal özellikler:** yok
- ✅ **İçerik derecelendirmesi:** Herkes / PEGI 3 / 3+
- ✅ **Kapalı test sürümü:** AAB v2 (foto izni yok) yüklendi
- ✅ **Hedef kitle ve içerik:** 18+, "çocuklara yönelik" = Hayır (Families kapsamı dışında)
- ✅ **İletişim e-postası:** `ibrahimyasar68@hotmail.com` (mağaza ayarları + içerik derecelendirmesi)
- ✅ **Web sitesi alanı** düzeltildi
- ✅ **Diğer App content görevleri:** reklam yok · erişim kısıtlaması yok · haber değil · devlet değil
- ✅ **Store listing:** metinler + ikon + feature graphic + ekran görüntüleri yüklendi
- ✅ **Kapalı test → test edenler** eklendi
- 🕒 **İNCELEMEYE GÖNDERİLDİ — sonuç bekleniyor**

---

## ŞU AN: inceleme sonucu bekleniyor
Google kapalı test incelemesi genelde birkaç saat–birkaç gün sürer; sonuç Play Console'a
ve `ibrahimyasar68@hotmail.com` adresine düşer.

### Onaylanırsa
1. Kapalı test linkini test edenlere gönder, cihazda gerçek kurulumu doğrula
2. Üretim (Production) sürümüne yükseltmeden önce: aynı AAB'yi Production track'e taşı
3. Yeni sürüm çıkarken `pubspec.yaml` içindeki versionCode'u artır (`1.0.0+2` → `1.0.1+3`)

### Reddedilirse
- Ret gerekçesi e-postada + Console'da "Policy status" altında yazar
- Muhtemel gerekçeler: Data safety–gerçek davranış uyuşmazlığı, gizlilik politikası içeriği,
  AI içerik/sağlık iddiası uyarısı → tam açıklamadaki "ÖNEMLİ UYARI" bölümü bunu karşılamak için var

---

## Toolchain güncellemesi (2026-11-26) ✅
Flutter 3.47.9 eski Android araçlarını reddediyordu; üçü birden yükseltildi ve doğrulandı:
- Gradle **8.12 → 8.14** (`android/gradle/wrapper/gradle-wrapper.properties`)
- AGP **8.9.1 → 8.11.1**, Kotlin **2.1.0 → 2.2.20** (`android/settings.gradle.kts`)
- `key.properties` → keystore yolu `~/keyStore/bebeSepeti-upload-keystore.jks` olarak düzeltildi

Emülatörde debug çalışıyor; release AAB derlendi ve `jarsigner` ile doğrulandı (66.5 MB — Flutter
yükseltmesiyle 52 MB'den büyüdü). Flutter ileride Gradle 9.1 / AGP 9.0.1 / Kotlin 2.3.20 isteyecek
(şu an sadece uyarı). **Play'e yeni AAB yüklerken versionCode artırılmalı** (`1.0.0+2` → sonraki).

## iOS desteği eklendi (2026-12-02) ✅
Proje Android-only'di (`ios/` klasörü hiç yoktu). iOS platformu oluşturuldu ve iPhone 17
simülatöründe çalıştığı doğrulandı — üç sekme de (Kamera / Geçmiş / Profil) sorunsuz.

- **iOS bundle id:** `com.iylabs.bebesepeti` (Android ile aynı)
- **Info.plist:** görünen ad BebeSepeti, Türkçe kamera + fotoğraf izin açıklamaları, tr/en yerelleştirme
- **Podfile:** `permission_handler` için yalnızca kamera + fotoğraf izinleri derlenecek şekilde ayarlandı
- iOS ikonları ve native açılış ekranı üretildi · deployment target iOS 15.0
- Kodda platform dallanması yoktu, ortak kod olduğu gibi çalıştı

⚠️ **Simülatörde kamera yok** — uygulama doğru şekilde "Kamera bulunamadı / Galeriden Seç"
ekranına düşüyor. Gerçek kamera akışı ancak fiziksel iPhone'da test edilebilir.

### App Store için kalanlar (henüz yapılmadı)
1. Apple Developer Program üyeliği (yıllık ücretli)
2. Xcode'da signing team seçimi + provisioning profile
3. App Store Connect'te uygulama kaydı
4. iPhone ekran görüntüleri (Play'dekiler kullanılamaz, farklı boyut isteniyor)
5. Gizlilik "Nutrition Label" formu (Play'deki Data safety'nin Apple karşılığı)

**Yol üzerinde bir hata düzeltildi:** açık temada başlık renkleri tanımlı değildi → krem zeminde
görünmez beyaz çıkıyorlardı. **Bu hata Android'de de vardı** (boş geçmiş ekranı başlığı).
`lib/core/constants/app_theme.dart` düzeltildi. Play'e bir sonraki yüklemede bu da gider.

## Sıradaki geliştirme işleri (yayından bağımsız)
- `final_1.png` ekran görüntüsü **eski metni** gösteriyor: "Etiketi yakından ve net çekin".
  Koddaki güncel metin `camera_screen.dart:209` → "Fotoğrafı uygun şekilde ve net çekin".
  Bir sonraki store listing güncellemesinde bu kare yenilenmeli.
- Yol haritası: çoklu çocuk profili · barkod / recall sorgusu · offline analiz kuyruğu
- Backend proxy (Gemini API anahtarını istemciden çıkarmak için)

## Ekran görüntüsü haritası (doğrulandı)
| Dosya | Boyut | Ekran |
|---|---|---|
| `final_0.png` | 1080×1920 | Splash (sadece logo) — store'a uygun değil |
| `final_1.png` | 1080×2220 | Kamera + "Galeriden Seç / Fotoğraf Çek" |
| `final_2.png` | 1080×2220 | Güvenlik Raporu — **Güvenli** (şeftali) |
| `final_3.png` | 1080×2220 | Güvenlik Raporu — **Dikkat** (yumurta) |
| `final_4.png` | 1080×2220 | Geçmiş Raporlar + arama/filtre |
| `final_5.png` | 1080×2400 | Çocuk Profili (yaş + alerjenler) |

`data-safety-formu.md` diskte yok — Console'daki Data safety görevi zaten tamamlanmış durumda.
