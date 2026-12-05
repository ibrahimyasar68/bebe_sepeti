import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_strings.dart';
import '../widgets/app_bottom_nav.dart';
import 'camera_provider.dart';

/// Uygulama açılışında gösterilen kamera önizleme ekranı
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _initStarted = false;

  /// dispose sırasında ref kullanılamadığından controller ayrıca tutulur
  CameraController? _controller;

  FlashMode _flashMode = FlashMode.off;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _currentZoom = 1.0;
  double _baseZoom = 1.0;

  /// Build sırasında yalnızca bir kez, çerçeve çizildikten sonra tetiklenir
  /// (build içinde provider değiştirmek yasak olduğundan post-frame'e alınır)
  void _scheduleInit(List<CameraDescription> cameras) {
    if (_initStarted) return;
    _initStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initCamera(cameras);
    });
  }

  Future<void> _initCamera(List<CameraDescription> cameras) async {
    if (cameras.isEmpty) {
      ref.read(cameraControllerProvider.notifier).setNoCamera();
      return;
    }
    await ref.read(cameraControllerProvider.notifier).initialize(cameras.first);
    final controller = ref.read(cameraControllerProvider).controller;
    if (controller == null || !mounted) return;
    final minZoom = await controller.getMinZoomLevel();
    final maxZoom = await controller.getMaxZoomLevel();
    if (!mounted) return;
    setState(() {
      _minZoom = minZoom;
      // Aşırı dijital zoom bulanıklaştırır; 8x ile sınırla
      _maxZoom = maxZoom.clamp(1.0, 8.0);
    });
  }

  /// Hata sonrası "Tekrar dene": izin istenir ve kamera yeniden başlatılır
  Future<void> _retry() async {
    await Permission.camera.request();
    await ref.read(cameraControllerProvider.notifier).reset();
    if (!mounted) return;
    setState(() {
      _initStarted = false;
      _flashMode = FlashMode.off;
      _currentZoom = 1.0;
    });
    // availableCameras yeniden okunur (izin yeni verilmiş olabilir)
    ref.invalidate(availableCamerasProvider);
  }

  @override
  void dispose() {
    // Controller global yaşadığından ekrandan çıkarken fener açık kalmasın
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      controller.setFlashMode(FlashMode.off);
    }
    super.dispose();
  }

  Future<void> _cycleFlashMode() async {
    final controller = ref.read(cameraControllerProvider).controller;
    if (controller == null || !controller.value.isInitialized) return;
    final next = switch (_flashMode) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.torch,
      _ => FlashMode.off,
    };
    try {
      await controller.setFlashMode(next);
      if (mounted) setState(() => _flashMode = next);
    } catch (_) {
      // Cihaz flaşı desteklemiyorsa sessizce yok say
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _baseZoom = _currentZoom;
  }

  Future<void> _onScaleUpdate(ScaleUpdateDetails details) async {
    final controller = ref.read(cameraControllerProvider).controller;
    if (controller == null || !controller.value.isInitialized) return;
    final zoom = (_baseZoom * details.scale).clamp(_minZoom, _maxZoom);
    if ((zoom - _currentZoom).abs() < 0.01) return;
    await controller.setZoomLevel(zoom);
    if (mounted) setState(() => _currentZoom = zoom);
  }

  Future<void> _takePhoto() async {
    final controller = ref.read(cameraControllerProvider).controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      context.push('/preview', extra: file.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorCamera)),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    context.push('/preview', extra: image.path);
  }

  IconData get _flashIcon => switch (_flashMode) {
        FlashMode.off => Icons.flash_off,
        FlashMode.auto => Icons.flash_auto,
        _ => Icons.flashlight_on,
      };

  @override
  Widget build(BuildContext context) {
    final camerasAsync = ref.watch(availableCamerasProvider);
    final cameraState = ref.watch(cameraControllerProvider);
    _controller = cameraState.controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Hakkında',
            onPressed: () => context.push('/about'),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: camerasAsync.when(
        data: (cameras) {
          _scheduleInit(cameras);
          if (cameraState.error != null) {
            return _CameraErrorView(
              type: cameraState.error!,
              onRetry: _retry,
              onOpenSettings: openAppSettings,
              onPickGallery: _pickFromGallery,
            );
          }
          final controller = cameraState.controller;
          if (controller == null || !controller.value.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildCameraPreview(controller);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _CameraErrorView(
          type: CameraErrorType.unknown,
          onRetry: _retry,
          onOpenSettings: openAppSettings,
          onPickGallery: _pickFromGallery,
        ),
      ),
    );
  }

  Widget _buildCameraPreview(CameraController controller) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          child: CameraPreview(controller),
        ),
        // Çekim ipucu
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '🔍 Fotoğrafı uygun şekilde ve net çekin',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        ),
        // Flaş düğmesi
        Positioned(
          top: 52,
          right: 16,
          child: Material(
            color: Colors.black.withValues(alpha: 0.45),
            shape: const CircleBorder(),
            child: IconButton(
              icon: Icon(_flashIcon, color: Colors.white),
              tooltip: 'Flaş',
              onPressed: _cycleFlashMode,
            ),
          ),
        ),
        // Zoom göstergesi
        if (_currentZoom > 1.05)
          Positioned(
            bottom: 96,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${_currentZoom.toStringAsFixed(1)}x',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24,
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text(AppStrings.pickFromGallery),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text(AppStrings.takePhoto),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kamera açılamadığında gösterilen bilgilendirme ve kurtarma ekranı
class _CameraErrorView extends StatelessWidget {
  final CameraErrorType type;
  final VoidCallback onRetry;
  final Future<bool> Function() onOpenSettings;
  final VoidCallback onPickGallery;

  const _CameraErrorView({
    required this.type,
    required this.onRetry,
    required this.onOpenSettings,
    required this.onPickGallery,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, title, message) = switch (type) {
      CameraErrorType.permissionDenied => (
          Icons.no_photography_outlined,
          AppStrings.cameraPermissionTitle,
          AppStrings.cameraPermissionMessage,
        ),
      CameraErrorType.noCamera => (
          Icons.videocam_off_outlined,
          AppStrings.cameraNoneTitle,
          AppStrings.cameraNoneMessage,
        ),
      CameraErrorType.unknown => (
          Icons.error_outline,
          AppStrings.cameraErrorTitle,
          AppStrings.cameraErrorMessage,
        ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            if (type == CameraErrorType.permissionDenied)
              ElevatedButton.icon(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings),
                label: const Text(AppStrings.openSettings),
              ),
            if (type != CameraErrorType.noCamera) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AppStrings.retry),
              ),
            ],
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onPickGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text(AppStrings.pickFromGallery),
            ),
          ],
        ),
      ),
    );
  }
}
