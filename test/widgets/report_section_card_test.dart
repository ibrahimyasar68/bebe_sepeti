import 'package:bebe_sepeti/presentation/widgets/report_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ReportSectionCard rapor metnini gösterir', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReportSectionCard(text: 'Test rapor metni'),
        ),
      ),
    );

    expect(find.text('Test rapor metni'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });
}
