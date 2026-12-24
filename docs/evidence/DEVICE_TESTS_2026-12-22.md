# Gerçek cihaz testleri – 22 Aralık 2026

**Kurulum:**
- **Sunucu:** RTX 5060 Laptop (8 GB), şarjda, `start_demo.ps1` ile açıldı.
- **Ağ:** Evdeki Wi-Fi ağı (192.168.1.x). Bilgisayar ve iki telefon aynı ağdaydı.
- **Android:** Samsung telefon, release APK (`http://<IP>:8000/SeeItOn.apk`, 21 Aralık derlemesi). Sunucu adresi uygulamanın Ayarlar ekranından girildi.
- **iPhone:** Safari, `https://<IP>:8443`, kendi imzalı sertifika.

**Aynı gün çalıştırılan otomatik testler:** regresyon `regression/2026-12-22_1544`.
- Backend: 91 test geçti.
- Flutter: 223 test geçti, statik analizde sorun yok.
- Hız (tam kalite): ~11,5 sn.
- Kalite (VITON-HD): 50/50 çift başarılı, SSIM 0,865, LPIPS 0,136.

Ekran görüntüleri kişisel fotoğraf içerdiği için repoya eklenmedi. Raporda yalnızca manken görüntüleri kullanılacak.

## Android (release APK)

| # | Senaryo | Sonuç |
|---|---|---|
| 1 | Giriş ve kayıt ekranları | ✓ |
| 2 | Manken + örnek üst giyim (kapüşonlu, balıkçı yaka) | ✓ ~11,6 sn |
| 3 | Manken + örnek alt giyim (chino, geniş pantolon) | ✓ ~11,6–11,7 sn |
| 4 | Kendi fotoğrafıyla deneme (galeri) | ✓ 11,3 sn |
| 5 | 360° Dönüş: kadın ve erkek manken; ön, yan ve arka görünüm | ✓ |
| 6 | Sonucu gardıroba kaydetme, Üst/Alt filtresi | ✓ |
| 7 | Kıyafet rafı: kendi kıyafetini ekleme, seçme, silme | ✓ |
| 8 | Ayarlar: İngilizce, açık tema, sunucu adresi, hesap silme onay kutusu | ✓ |
| 9 | Uygulama içi kamera ve Canlı Dene (ön kamera, Üst/Alt, tam kaliteyle kaydet) | ✓ kayıt 11,6 sn |
| 10 | Sunucu kapalıyken hata ekranı ("Tekrar dene") ve "Örnek sonucu göster" | ✓ |

Not: Sunucu adresi girilmeden "Backend açık mı?" uyarısı çıkıyor. Bu beklenen davranış: APK'nın varsayılan adresi emülatör içindir.

## iPhone (Safari, HTTPS)

| # | Senaryo | Sonuç |
|---|---|---|
| 1 | 360° Dönüş: erkek manken, kareli gömlek; yan ve arka görünüm, kaydırarak döndürme | ✓ |
| 2 | Canlı Dene: arka kamera, ayna karşısında, kareli gömlek önizlemesi | ✓ |
| 3 | Canlı Dene'den tam kaliteyle kaydet (kareli gömlek) | ✓ 11,9 sn |
| 4 | Kendi fotoğrafıyla desenli kazak | ✓ 11,7 sn |

## Gözlemler (bilinen sınırlar, KNOWN_LIMITATIONS)

- **Canlı önizlemede renk ve doku:** Önizleme hız için az adımla üretildiğinden renk biraz soluk ve doku kaba görünebiliyor. Tam kaliteli sonuç bunu düzeltiyor.
- **Kola ya da ele değen kıyafet:** Kıyafet kola veya ele değdiğinde bileğe kumaş parçası taşabiliyor. Telefonu tutan elin çevresinde hafif bulanıklık oluşabiliyor.
- **Kareli gömlek görseli:** Görsel düşük çözünürlüklü, ekran görüntüsünden kırpıldı. Bu yüzden kareli desen tam kalitede baskı desenine benzeyebiliyor.
