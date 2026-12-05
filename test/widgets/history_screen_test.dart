import 'package:bebe_sepeti/domain/entities/analysis_report.dart';
import 'package:bebe_sepeti/presentation/history/history_provider.dart';
import 'package:bebe_sepeti/presentation/history/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testte boş geçmiş döndüren sahte notifier
class _EmptyHistoryNotifier extends ReportHistoryNotifier {
  @override
  Future<List<AnalysisReport>> build() async => [];
}

void main() {
  testWidgets('Geçmiş boşsa bilgilendirme metni gösterilir', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reportHistoryProvider.overrideWith(_EmptyHistoryNotifier.new),
        ],
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Henüz kaydedilmiş bir rapor yok.'), findsOneWidget);
  });
}
