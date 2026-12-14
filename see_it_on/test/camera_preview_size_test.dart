import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_it_on/services/camera_service.dart';

void main() {
  group('kamera önizleme boyutu', () {
    test('dikey telefonda yatay kamera oranı ters çevrilir', () {
      expect(previewAspectRatio(16 / 9, landscape: false), closeTo(9 / 16, 1e-9));
      expect(previewAspectRatio(4 / 3, landscape: true), closeTo(4 / 3, 1e-9));
    });

    test('iPhone Safari: akış zaten dikey gelirse ters çevrilmez (yakınlaştırma hatası)', () {
      expect(previewAspectRatio(9 / 16, landscape: false), closeTo(9 / 16, 1e-9));
      expect(previewAspectRatio(9 / 16, landscape: true), closeTo(16 / 9, 1e-9));
    });

    test('geçersiz oran 3:4 kabul edilir', () {
      expect(previewAspectRatio(0, landscape: false), 3 / 4);
      expect(previewAspectRatio(double.nan, landscape: false), 3 / 4);
    });

    test('önizleme 3:4 vizörü taşmadan değil, kaplayarak doldurur (gerçek piksel boyutu)', () {
      const box = Size(300, 400);
      // 9:16 dikey görüntü: genişlik vizöre eşit, yükseklik taşar ve kırpılır
      final tall = coverSize(box, 9 / 16);
      expect(tall.width, 300);
      expect(tall.height, closeTo(533.33, 0.01));
      // 4:3 yatay görüntü (masaüstü web kamerası): yükseklik eşit, genişlik taşar
      final wide = coverSize(box, 4 / 3);
      expect(wide.height, 400);
      expect(wide.width, closeTo(533.33, 0.01));
      // Eskiden önizleme 1 birimlik kutuda çizilip ölçekleniyordu; artık en az vizör kadar büyük
      for (final s in [tall, wide]) {
        expect(s.width >= box.width && s.height >= box.height, isTrue);
      }
    });

    test('boş alanda boyut değişmez', () {
      expect(coverSize(Size.zero, 1), Size.zero);
    });
  });
}
