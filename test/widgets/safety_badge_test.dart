import 'package:bebe_sepeti/presentation/widgets/safety_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Güvenli rapor metni için Güvenli rozeti gösterilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafetyBadge.fromReportText('✅ UYGUNLUK: Güvenli'),
        ),
      ),
    );

    expect(find.text('Güvenli'), findsOneWidget);
  });

  testWidgets('Uygun değil rapor metni için Uygun Değil rozeti gösterilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafetyBadge.fromReportText('❌ Bu ürün 0-7 yaş için uygun değil'),
        ),
      ),
    );

    expect(find.text('Uygun Değil'), findsOneWidget);
  });
}
