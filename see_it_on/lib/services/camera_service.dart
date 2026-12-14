import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kullanıcı kamera iznini vermedi (veya sistem kısıtladı).
class CameraAccessDeniedException implements Exception {
  const CameraAccessDeniedException();
}

/// Cihazda kullanılabilir kamera yok.
class NoCameraException implements Exception {
  const NoCameraException();
}

/// Kamera eklentisinin hata kodunu uygulamanın hatalarına çevirir; tanınmayan kodlar için `null`.
/// Kodlar: Android/iOS `CameraAccessDenied*`, `CameraAccessRestricted`; web `cameraPermission`, `cameraNotFound`.
/// `CameraPermissionsRequestOngoing` bilerek eşleşmez: izin penceresi hâlâ açıktır, reddedilmemiştir.
Exception? classifyCameraError(String code) {
  const denied = {
    'CameraAccessDenied',
    'CameraAccessDeniedWithoutPrompt',
    'CameraAccessRestricted',
    'cameraPermission',
  };
  const missing = {'cameraNotFound', 'noCamerasAvailable'};
  if (denied.contains(code)) return const CameraAccessDeniedException();
  if (missing.contains(code)) return const NoCameraException();
  return null;
}

/// Uygulama içi kamera. Ekran bu arayüze bağlıdır; testlerde sahte servis verilir.
///
/// İleride canlı AR (2. aşama) için aynı servise kare akışı (`startImageStream`) eklenip
/// bir `FrameAnalyzer`'a (ör. ML Kit poz algılama) bağlanacak; ekranın değişmesi gerekmez.
abstract class CameraService {
  Future<void> init({bool front = true});
  Widget preview();
  Future<Uint8List> capture();
  Future<void> switchCamera();
  Future<void> dispose();
  bool get hasMultipleCameras;

  /// Ön (selfie) kamera mı; önizleme aynalı göründüğü için sonuç da aynalanarak gösterilir
  bool get isFront;
}

/// `camera` eklentisiyle gerçek kamera.
class PluginCameraService implements CameraService {
  /// Fotoğraf çekiminde yüksek çözünürlük (veryHigh, 1080p): model kişiyi kadrajdan kırpıp
  /// büyüttüğü için 720p çekimde sonuç bulanıklaşıyordu. Canlı denemede 720p yeterli ve hızlı.
  PluginCameraService({this.resolution = ResolutionPreset.high});

  final ResolutionPreset resolution;
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  bool _front = true;

  /// Her init ve dispose artırır; bekleme sırasında geçersiz kalmış bir init,
  /// açtığı kamerayı kendisi kapatır (ör. izin penceresi açıkken ekran kapatıldı).
  int _generation = 0;

  @override
  bool get hasMultipleCameras => _cameras.length > 1;

  @override
  bool get isFront => _front;

  @override
  Future<void> init({bool front = true}) async {
    final generation = ++_generation;
    _front = front;
    // Önceki kamera, yenisi açılmadan önce bırakılır (Android aynı anda iki kamerayı açamayabilir)
    final old = _controller;
    _controller = null;
    try {
      await old?.dispose();
      if (_cameras.isEmpty) _cameras = await availableCameras();
      if (generation != _generation) return;
      if (_cameras.isEmpty) throw const NoCameraException();
      final wanted = front ? CameraLensDirection.front : CameraLensDirection.back;
      final camera = _cameras.firstWhere((c) => c.lensDirection == wanted, orElse: () => _cameras.first);
      final controller = CameraController(camera, resolution, enableAudio: false);
      try {
        await controller.initialize();
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
      if (generation != _generation) {
        await controller.dispose();
        return;
      }
      _controller = controller;
    } on CameraException catch (e) {
      throw classifyCameraError(e.code) ?? e;
    }
  }

  @override
  Widget preview() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    // Önizleme 3:4 alanı kaplayacak gerçek boyutta çizilir (kırpılarak). Ölçekleme dönüşümü
    // (FittedBox) kullanılmaz: web'de kamera görüntüsü bir HTML <video> öğesidir ve dönüşümle
    // büyütülmez; 1 piksellik kutuda kalıp vizör kararıyordu (telefon testi).
    return ValueListenableBuilder<CameraValue>(
      valueListenable: c,
      builder: (context, value, _) => LayoutBuilder(
        builder: (context, box) {
          final size = coverSize(
            box.biggest,
            previewAspectRatio(value.aspectRatio, landscape: _isLandscape(value)),
          );
          return ClipRect(
            child: OverflowBox(
              minWidth: size.width,
              maxWidth: size.width,
              minHeight: size.height,
              maxHeight: size.height,
              child: CameraPreview(c),
            ),
          );
        },
      ),
    );
  }

  static bool _isLandscape(CameraValue value) {
    final orientation = value.previewPauseOrientation ?? value.lockedCaptureOrientation ?? value.deviceOrientation;
    return orientation == DeviceOrientation.landscapeLeft || orientation == DeviceOrientation.landscapeRight;
  }

  @override
  Future<Uint8List> capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) throw const NoCameraException();
    final file = await c.takePicture();
    return file.readAsBytes();
  }

  @override
  Future<void> switchCamera() => init(front: !_front);

  @override
  Future<void> dispose() async {
    _generation++;
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}

/// Önizlemenin ekrandaki en/boy oranı. Android kamera oranını yatay verir (4:3, 16:9);
/// iPhone Safari'de (web) akış zaten dikeydir ve oran 1'den küçük gelir. Telefon dikeyken
/// dikey (küçük olan), yatayken yatay oran kullanılır; ters çevirmek web'de görüntüyü ~3 kat
/// yakınlaştırıyordu (telefon testi).
double previewAspectRatio(double cameraAspectRatio, {required bool landscape}) {
  if (cameraAspectRatio <= 0 || !cameraAspectRatio.isFinite) return 3 / 4;
  final wide = cameraAspectRatio >= 1 ? cameraAspectRatio : 1 / cameraAspectRatio;
  return landscape ? wide : 1 / wide;
}

/// [aspect] oranındaki bir görüntünün [box] alanını tamamen kaplaması için gereken boyut
/// (BoxFit.cover gibi; taşan kısım kırpılır).
Size coverSize(Size box, double aspect) {
  if (box.isEmpty || !box.isFinite) return box;
  if (box.width / box.height > aspect) return Size(box.width, box.width / aspect);
  return Size(box.height * aspect, box.height);
}
