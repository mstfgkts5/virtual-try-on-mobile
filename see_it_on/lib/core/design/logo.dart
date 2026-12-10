import 'package:flutter/material.dart';

import 'tokens.dart';

/// SeeItOn işareti: askı. Uygulama ikonuyla (web/icons, Android mipmap, iOS AppIcon) aynı çizim;
/// tools/make_icons.py ikonları bu yollardan üretir. Vektör olduğu için temaya göre renk alır.
class SeeItOnMark extends StatelessWidget {
  const SeeItOnMark({super.key, this.size = 40, this.color});

  /// Genişlik; yükseklik orana göre hesaplanır.
  final double size;

  /// Verilmezse temanın vurgu rengi.
  final Color? color;

  static const _aspect = _HangerPainter.viewHeight / _HangerPainter.viewWidth;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'SeeItOn',
        image: true,
        child: CustomPaint(
          size: Size(size, size * _aspect),
          painter: _HangerPainter(color ?? context.tokens.accent),
        ),
      );
}

/// İşaret + "SeeItOn" yazısı (tanıtım ve giriş ekranlarının başlığı).
class SeeItOnLogo extends StatelessWidget {
  const SeeItOnLogo({super.key, this.markSize = 44, this.textStyle});

  final double markSize;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? Theme.of(context).textTheme.displaySmall;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SeeItOnMark(size: markSize),
        const SizedBox(height: 6),
        Text('SeeItOn', textAlign: TextAlign.center, style: style),
      ],
    );
  }
}

class _HangerPainter extends CustomPainter {
  _HangerPainter(this.color);

  final Color color;

  // İkon çiziminin 512'lik koordinatlarında askının çevresi (çizgi kalınlığı dahil)
  static const viewLeft = 72.0, viewTop = 72.0, viewWidth = 368.0, viewHeight = 288.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / viewWidth;
    canvas
      ..save()
      ..scale(s)
      ..translate(-viewLeft, -viewTop);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final hook = Path()
      ..moveTo(256, 186)
      ..lineTo(256, 170)
      ..cubicTo(256, 158, 266, 152, 278, 148)
      ..cubicTo(298, 142, 306, 124, 300, 108)
      ..cubicTo(294, 92, 274, 84, 258, 90)
      ..cubicTo(246, 95, 240, 104, 238, 114);
    final body = Path()
      ..moveTo(256, 186)
      ..lineTo(96, 318)
      ..cubicTo(84, 328, 90, 348, 106, 348)
      ..lineTo(406, 348)
      ..cubicTo(422, 348, 428, 328, 416, 318)
      ..close();
    canvas
      ..drawPath(hook, paint)
      ..drawPath(body, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_HangerPainter old) => old.color != color;
}
