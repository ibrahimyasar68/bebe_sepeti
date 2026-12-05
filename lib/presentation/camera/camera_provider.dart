import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cihazdaki kullanılabilir kameraları sağlayan provider
final availableCamerasProvider = FutureProvider<List<CameraDescription>>((ref) async {
  return availableCameras();
});

/// Kamera başlatılırken oluşabilecek hata türleri
enum CameraErrorType { permissionDenied, noCamera, unknown }

/// Kamera controller'ının o anki durumu (hazır / hata / başlatılıyor)
class CameraState {
  final CameraController? controller;
  final CameraErrorType? error;

  const CameraState({this.controller, this.error});

  bool get isReady =>
      controller != null && controller!.value.isInitialized;
}

/// Aktif kamera controller'ını ve hata durumunu yöneten state notifier
class CameraControllerNotifier extends StateNotifier<CameraState> {
  CameraControllerNotifier() : super(const CameraState());

  Future<void> initialize(CameraDescription description) async {
    try {
      // enableAudio: false → uygulama yalnızca fotoğraf çekiyor; mikrofon izni
      // istemesini engeller (Play izinleri ve gizlilik açısından sadeleştirir).
      final controller = CameraController(
        description,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      state = CameraState(controller: controller);
    } on CameraException catch (e) {
      state = CameraState(error: _mapError(e.code));
    } catch (_) {
      state = const CameraState(error: CameraErrorType.unknown);
    }
  }

  /// Cihazda hiç kamera bulunmadığında çağrılır
  void setNoCamera() {
    state = const CameraState(error: CameraErrorType.noCamera);
  }

  /// Yeniden denemeden önce durumu sıfırlar
  Future<void> reset() async {
    final old = state.controller;
    state = const CameraState();
    await old?.dispose();
  }

  CameraErrorType _mapError(String code) {
    final c = code.toLowerCase();
    if (c.contains('denied') || c.contains('permission')) {
      return CameraErrorType.permissionDenied;
    }
    return CameraErrorType.unknown;
  }

  @override
  Future<void> dispose() async {
    await state.controller?.dispose();
    super.dispose();
  }
}

final cameraControllerProvider =
    StateNotifierProvider<CameraControllerNotifier, CameraState>((ref) {
  return CameraControllerNotifier();
});
