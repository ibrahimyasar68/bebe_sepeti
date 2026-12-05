import 'package:bebe_sepeti/app.dart';
import 'package:bebe_sepeti/presentation/camera/camera_provider.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Uygulama doğrudan kamera ekranıyla açılır', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Testte kamera eklentisi olmadığından boş liste döndürülür
          availableCamerasProvider
              .overrideWith((ref) async => <CameraDescription>[]),
        ],
        child: const BebeSepetiApp(),
      ),
    );
    await tester.pump();

    // Kamera ekranının app bar başlığı görünür
    expect(find.text('BebeSepeti'), findsOneWidget);
  });
}
