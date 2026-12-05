import 'dart:io';
import 'dart:typed_data';

/// Görsel dosyalarıyla ilgili yardımcı fonksiyonlar
class ImageUtils {
  ImageUtils._();

  /// Verilen dosya yolundaki görseli baytlara dönüştürür
  static Future<Uint8List> fileToBytes(String path) {
    return File(path).readAsBytes();
  }
}
