import 'dart:typed_data';

import 'package:bebe_sepeti/domain/entities/analysis_report.dart';
import 'package:bebe_sepeti/domain/repositories/analysis_repository.dart';
import 'package:bebe_sepeti/domain/usecases/analyze_image_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAnalysisRepository extends Mock implements AnalysisRepository {}

void main() {
  late MockAnalysisRepository repository;
  late AnalyzeImageUsecase usecase;

  setUpAll(() {
    registerFallbackValue(
      AnalysisReport(
        reportText: '',
        imagePath: '',
        category: ReportCategory.bilinmiyor,
        createdAt: DateTime.now(),
      ),
    );
  });

  setUp(() {
    repository = MockAnalysisRepository();
    usecase = AnalyzeImageUsecase(repository);
  });

  final bytes = Uint8List.fromList([1, 2, 3]);

  test('yiyecek fotoğrafı analiz edilince doğru kategori atanır', () async {
    const reportText = '🍎 ÜRÜN ADI: Elma Püresi\n✅ UYGUNLUK: Güvenli';
    when(() => repository.analyzeImage(bytes,
        knownAllergies: any(named: 'knownAllergies'))).thenAnswer((_) async => reportText);
    when(() => repository.saveReport(any())).thenAnswer(
      (inv) async =>
          (inv.positionalArguments.first as AnalysisReport).copyWith(id: 1),
    );

    final result = await usecase.execute(bytes, '/tmp/food.jpg');

    expect(result.category, ReportCategory.yiyecek);
    expect(result.id, 1);
    verify(() => repository.saveReport(any())).called(1);
  });

  test('oyuncak fotoğrafı analiz edilince doğru kategori atanır', () async {
    const reportText = '🧸 OYUNCAK TÜRÜ: Ahşap Blok\n⭐ GÜVENLİK PUANI: 9';
    when(() => repository.analyzeImage(bytes,
        knownAllergies: any(named: 'knownAllergies'))).thenAnswer((_) async => reportText);
    when(() => repository.saveReport(any())).thenAnswer(
      (inv) async =>
          (inv.positionalArguments.first as AnalysisReport).copyWith(id: 2),
    );

    final result = await usecase.execute(bytes, '/tmp/toy.jpg');

    expect(result.category, ReportCategory.oyuncak);
  });

  test('elbise fotoğrafı analiz edilince doğru kategori atanır', () async {
    const reportText = '👗 KUMAŞ TÜRÜ: %100 Pamuk\n🤧 ALERJİ POTANSİYELİ: Düşük';
    when(() => repository.analyzeImage(bytes,
        knownAllergies: any(named: 'knownAllergies'))).thenAnswer((_) async => reportText);
    when(() => repository.saveReport(any())).thenAnswer(
      (inv) async =>
          (inv.positionalArguments.first as AnalysisReport).copyWith(id: 3),
    );

    final result = await usecase.execute(bytes, '/tmp/clothing.jpg');

    expect(result.category, ReportCategory.elbise);
  });
}
