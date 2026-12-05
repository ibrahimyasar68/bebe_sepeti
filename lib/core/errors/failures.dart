/// Uygulama içinde fırlatılan hataları temsil eden temel sınıf
sealed class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

/// Kamera erişimi veya çekim sırasında oluşan hata
class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

/// Yapay zeka analizi sırasında oluşan hata (ağ, API anahtarı, vb.)
class AnalysisFailure extends Failure {
  const AnalysisFailure(super.message);
}

/// Yerel veritabanı işlemleri sırasında oluşan hata
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// PDF oluşturma veya paylaşım sırasında oluşan hata
class PdfFailure extends Failure {
  const PdfFailure(super.message);
}
