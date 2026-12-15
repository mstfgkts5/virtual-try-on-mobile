import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// [SpinViewer]'ın konumunu dışarıdan okumak ve "Döndür" ile oynatmak için.
/// `position` 0 ile kare sayısı arasında süreklidir; 2,5 = 2. ve 3. karenin yarı yarıya karışımı.
class SpinViewerController extends ChangeNotifier {
  double _position = 0;
  int _count = 0;
  bool _playing = false;
  VoidCallback? _start;
  VoidCallback? _stop;

  double get position => _position;
  bool get isPlaying => _playing;

  /// Tam turu baştan sona bir kez oynatır (tek karede bir şey yapmaz).
  void play() {
    if (_count < 2) return;
    _start?.call();
  }

  void stop() => _stop?.call();

  void _set(double value) {
    if (_count == 0) {
      _position = 0;
    } else {
      _position = value % _count;
      if (_position < 0) _position += _count;
    }
    notifyListeners();
  }

  void _setPlaying(bool value) {
    _playing = value;
    notifyListeners();
  }
}

/// Dönüş kareleri: parmakla sağa sola sürükledikçe kişi kendi etrafında döner.
/// Genişliğin tamamı kadar sürükleme = tam tur; komşu kareler arasında saydamlıkla geçiş yapılır.
/// Hızlıca kaydırıp bırakınca dönüş sürtünmeyle yavaşlayarak durur; dokununca hemen durur.
/// Görüntü hep net kalsın diye (telefon testi): bırakınca en yakın kareye oturur, "Döndür" her
/// karede bekleyip kısa bir geçişle sonrakine geçer (iki karenin karışımı ekranda kalmaz).
class SpinViewer extends StatefulWidget {
  const SpinViewer({super.key, required this.frames, this.controller});

  final List<ImageProvider> frames;
  final SpinViewerController? controller;

  @override
  State<SpinViewer> createState() => _SpinViewerState();
}

class _SpinViewerState extends State<SpinViewer> with TickerProviderStateMixin {
  static const perFrame = Duration(milliseconds: 900); // "Döndür"de kare başına süre
  static const _fade = 0.3; // kare süresinin son %30'u sonraki kareye geçiş

  late SpinViewerController _controller = widget.controller ?? SpinViewerController();
  late final AnimationController _anim = AnimationController(vsync: this);
  // Bırakınca en yakın kareye kısa kayış
  late final AnimationController _snap =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  double _snapFrom = 0, _snapTo = 0;
  int _playCount = 0;
  // Fırlatma eylemsizliği: konum (kare cinsinden) sürtünmeli bir simülasyonla ilerler
  late final AnimationController _fling = AnimationController.unbounded(vsync: this);
  static const _friction = 0.12; // küçüldükçe daha çabuk durur
  double _playFrom = 0;

  @override
  void initState() {
    super.initState();
    _attach();
    _anim.addListener(() {
      final raw = _anim.value * _playCount;
      final k = raw.floor();
      final f = raw - k;
      final step = f < 1 - _fade ? 0.0 : Curves.easeInOut.transform((f - (1 - _fade)) / _fade);
      _controller._set(_playFrom + k + step);
    });
    _snap.addListener(() {
      final v = Curves.easeOut.transform(_snap.value);
      _controller._set(_snapFrom + (_snapTo - _snapFrom) * v);
    });
    _fling.addListener(() => _controller._set(_fling.value));
    _anim.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller._set(_playFrom);
        _controller._setPlaying(false);
      }
    });
  }

  void _attach() {
    _controller
      .._count = widget.frames.length
      .._start = _play
      .._stop = _stopPlaying;
  }

  void _play() {
    _fling.stop(); // fırlatma ile oynatma aynı anda konumu yazmasın
    _snap.stop();
    _playCount = widget.frames.length;
    _playFrom = _controller.position.roundToDouble();
    _anim.duration = perFrame * _playCount;
    _controller._setPlaying(true);
    _anim.forward(from: 0);
  }

  void _snapToNearest() {
    if (widget.frames.length < 2 || !mounted) return;
    final from = _controller.position;
    final to = from.roundToDouble();
    if ((to - from).abs() < 0.001) return;
    _snapFrom = from;
    _snapTo = to;
    _snap.forward(from: 0);
  }

  void _stopPlaying() {
    _fling.stop();
    if (_anim.isAnimating) {
      _anim.stop();
      _controller._setPlaying(false);
    }
    _snapToNearest();
  }

  @override
  void didUpdateWidget(SpinViewer old) {
    super.didUpdateWidget(old);
    if (widget.controller != null && widget.controller != _controller) _controller = widget.controller!;
    // Kare sayısı değişince fırlatmanın mutlak konumu başka bir açıya denk gelir; fırlatma durdurulur
    if (old.frames.length != widget.frames.length) _fling.stop();
    // Yeni kareler gelince konum korunur
    _attach();
  }

  @override
  void dispose() {
    _anim.dispose();
    _snap.dispose();
    _fling.dispose();
    _controller
      .._start = null
      .._stop = null;
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onTouch() {
    _fling.stop();
    _snap.stop();
    if (_anim.isAnimating) {
      _anim.stop();
      _controller._setPlaying(false);
    }
  }

  void _onDragEnd(DragEndDetails d, double width) {
    final n = widget.frames.length;
    if (n < 2 || width <= 0) return;
    // px/sn → kare/sn; sola kaydırma ileri
    final velocity = -d.velocity.pixelsPerSecond.dx / width * n;
    if (velocity.abs() < 0.5) {
      _snapToNearest();
      return;
    }
    _fling.value = _controller.position;
    _fling.animateWith(FrictionSimulation(_friction, _controller.position, velocity)).whenComplete(_snapToNearest);
  }

  void _onDrag(DragUpdateDetails d, double width) {
    final n = widget.frames.length;
    if (n < 2 || width <= 0) return;
    _fling.stop();
    _snap.stop();
    if (_anim.isAnimating) {
      _anim.stop();
      _controller._setPlaying(false);
    }
    // Sola sürükleme saat yönünde ilerletir
    _controller._set(_controller.position - d.delta.dx / width * n);
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.frames;
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragDown: (_) => _onTouch(),
        onHorizontalDragUpdate: (d) => _onDrag(d, constraints.maxWidth),
        onHorizontalDragEnd: (d) => _onDragEnd(d, constraints.maxWidth),
        onHorizontalDragCancel: _snapToNearest,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (frames.isEmpty) return const SizedBox.expand();
            final p = _controller.position;
            final a = p.floor() % frames.length;
            final b = (a + 1) % frames.length;
            final t = p - p.floor();
            return Stack(
              fit: StackFit.expand,
              children: [
                Image(image: frames[a], fit: BoxFit.cover, gaplessPlayback: true),
                if (frames.length > 1 && t > 0.001)
                  Opacity(opacity: t, child: Image(image: frames[b], fit: BoxFit.cover, gaplessPlayback: true)),
              ],
            );
          },
        ),
      ),
    );
  }
}
