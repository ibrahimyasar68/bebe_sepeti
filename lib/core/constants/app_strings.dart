/// Uygulama genelinde kullanılan sabit metinler
class AppStrings {
  AppStrings._();

  static const appName = 'BebeSepeti';

  // Kamera ekranı
  static const takePhoto = 'Fotoğraf Çek';
  static const pickFromGallery = 'Galeriden Seç';
  static const inspect = 'İncele';
  static const showReport = 'Raporu Göster';
  static const retakePhoto = 'Yeniden Çek';
  static const history = 'Geçmiş Raporlar';
  static const openSettings = 'Ayarları Aç';
  static const retry = 'Tekrar Dene';

  // Kamera hata durumları
  static const cameraPermissionTitle = 'Kamera izni gerekli';
  static const cameraPermissionMessage =
      'Ürünlerin fotoğrafını çekebilmek için kamera iznine ihtiyacımız var. '
      'İzni ayarlardan açabilir veya galeriden fotoğraf seçebilirsiniz.';
  static const cameraNoneTitle = 'Kamera bulunamadı';
  static const cameraNoneMessage =
      'Bu cihazda kullanılabilir bir kamera bulunamadı. '
      'Bunun yerine galeriden bir fotoğraf seçebilirsiniz.';
  static const cameraErrorTitle = 'Kamera açılamadı';
  static const cameraErrorMessage =
      'Kamera başlatılırken bir sorun oluştu. Lütfen tekrar deneyin veya '
      'galeriden fotoğraf seçin.';

  // Sonuç ekranı
  static const savePdf = 'PDF Olarak Kaydet';
  static const share = 'Paylaş';
  static const open = 'Aç';
  static const pdfSaved = 'PDF kaydedildi';
  static const showDetails = 'Ayrıntılar';
  static const showSummary = 'Özet';
  static const analyzing = 'Analiz ediliyor...';
  static const errorGeneric = 'Bir hata oluştu, lütfen tekrar deneyin.';
  static const errorCamera = 'Kameraya erişilemedi.';
  static const errorAnalysis = 'Analiz tamamlanamadı, lütfen tekrar deneyin.';
  static const errorNoInternet =
      'İnternet bağlantısı kurulamadı. Lütfen bağlantınızı kontrol edip tekrar deneyin.';
  static const errorTimeout =
      'Analiz zaman aşımına uğradı. Bağlantınızı kontrol edip tekrar deneyin.';

  // Geçmiş ekranı
  static const noHistory = 'Henüz kaydedilmiş bir rapor yok.';
  static const noHistoryHint =
      'Bir ürünün fotoğrafını çekip incelediğinizde raporlarınız burada birikir.';
  static const startFirstAnalysis = 'İlk Analizini Yap';
  static const searchHint = 'Raporlarda ara';
  static const noMatch = 'Aramanıza uygun rapor bulunamadı.';
  static const clearFilters = 'Filtreleri temizle';
  static const deleteReportTitle = 'Raporu Sil';
  static const deleteReportMessage =
      'Bu rapor kalıcı olarak silinecek. Emin misiniz?';
  static const delete = 'Sil';
  static const cancel = 'Vazgeç';
  static const reportDeleted = 'Rapor silindi.';

  // Kategori etiketleri
  static const categoryFood = 'yiyecek';
  static const categoryToy = 'oyuncak';
  static const categoryClothing = 'elbise';
}
