# SeeItOn – Yol Haritası (Kasım – Aralık 2026)

Teslim: çalışan uygulama + rapor + sunum.

## 1. Hafta (3–9 Kasım) – Yerel AI motoru
- [x] Mevcut durumu git'e kaydet (`feat/catvton-backend` dalı)
- [x] IDM-VTON (Hugging Face Space) yerine CatVTON'u yerel GPU'da (RTX 5060, 8 GB) çalıştır
- [x] Backend'i yeniden yaz: kategori desteği (upper / lower / overall), gerçek süre ölçümü, anlaşılır hata mesajları
- [x] Örnek görsellerle GPU testi: upper ve overall başarılı, ~40 sn / görsel, en yüksek VRAM 4,4 GB
- [x] Kıyafet kenarındaki "hayalet" izi düzelt (repaint maskesi)
- [ ] Gerçek manken fotoğraflarıyla uygunluk değerlendirmesi ve test

## 2. Hafta (10–16 Kasım) – Alt giyim ve hatalar
- [x] Uygulamaya kategori seçimi (Üst / Alt / Tam kıyafet)
- [x] 8 test mankeni üretildi (Türk görünümü, kadın 160 cm / erkek 185 cm, S-M-L-XL) ve uygulama asset'lerine eklendi
- [x] Geliştirme için "girişi atla" butonu (sadece debug derlemede)
- [x] Örnek alt giyim katalogu (pantolon, etek, şort): RealVisXL ile 5 ürün fotoğrafı üretildi, uygulamada "Örnek" seçici
- [x] Alt giyim testi: chino / kumaş pantolon / kot başarılı (~40 sn). **Bilinen sınır:** hedef kıyafet mevcut kıyafetten kısaysa (şort, midi etek) sonuç uzuyor, çünkü CatVTON maskeyi mevcut kıyafetten çıkarıyor → raporda belgelenecek, uygulamada ipucu gösteriliyor
- [ ] (İsteğe bağlı) Kısa alt giyim için maskeyi kıyafet uzunluğuna göre kısaltma
- [ ] Alt giyimde renk doygunluğu biraz düşüyor (kot) → incele
- [x] Zaman aşımı, bağlantı ve model hataları için düzgün hata ekranları (17 Kasım): yükleme ekranı hata olunca kapanmaz, nedeni ve "Tekrar dene"yi gösterir; 360° dönüşte de "Tekrar dene"
- [x] Sahte değerleri kaldır (fit score, sahte yükleme adımları, kullanılmayan fit/pose ayarları)
- [x] Önce/sonra karşılaştırmasını düzelt: backend 3:4 kırpılmış kişi fotoğrafını da döndürsün, karşılaştırma onu kullansın

## 3. Hafta (17–23 Kasım) – Çoklu açı, gardırop, tasarım
- [x] **360° Dönüş Denemesi** (çoklu açının yerine): dönüş videosundan 8 kare çıkarılıp her biri giydirilir, arka kareler yüzden tanınıp arka kıyafet görseli kullanılır; parmakla döndürülen görüntüleyici, canlı ilerleme, iptal/kalp atışı; uygulamayla gelen hazır set
- [x] Yan ve arka açı kalitesi denendi (3/4 ön, profil, arka sunulabilir); sınırlar KNOWN_LIMITATIONS 4–6
- [x] Akıcı dönüş: 12 ana kare + RIFE ara kareleri (48 kare), sürüklemede eylemsizlik, JPEG kareler; hazır set 20 kare (ara)
- [x] Hız: varsayılan 15 adım · 576×768 (tek görsel 73,6 → 16,8 sn; şarjda ~8 sn) — `tests/bench_speed.py`
- [x] ~~Gerçek bir dönüş videosundan 48 karelik hazır set~~ — gerek kalmadı: 15 Aralık'ta video gerektirmeyen dönen manken (kadın/erkek) eklendi
- [x] ~~iPhone'da gerçek dönüş videosuyla dene~~ — dönen manken iPhone ve Android'de denendi (22 Aralık)
- [x] **Türkçe / İngilizce dil desteği** (Flutter gen-l10n): tüm ekranlar iki dilli, Ayarlar ekranından TR/EN, seçim kalıcı, 23 otomatik test
- [x] Kayıt ve giriş akışı: Supabase e-posta/şifre (doğrulamasız), oturum hatırlama (AuthGate), Ayarlar'da çıkış, TR/EN hata mesajları (hatalı şifre, kayıtlı e-posta, çok fazla deneme, bağlantı yok), 20 sn zaman aşımı, şifre göster/gizle — 43 test, gerçek hesapla tarayıcıda doğrulandı
- [ ] (Takip) Çevrimdışı açılışta süresi dolmuş oturum Supabase.initialize'ı askıda bırakabiliyor (kütüphane davranışı) — incele
- [x] Gardırop yeniden tasarlandı (krem tema, kategori filtresi, 3:4 kart ızgarası, detay: yakınlaştır/paylaş/sil) ve gerçek Supabase verisine bağlandı; kayıtlar kategoriyle, kullanıcının kendi klasörüne
- [x] Supabase kurulumu (`supabase/setup_wardrobe.sql`) çalıştırıldı; kaydet → gardırop → filtre → sil gerçek hesapla doğrulandı (2026-11-04)
- [x] Android release: INTERNET izni + yerel http backend için cleartext izni, uygulama adı "SeeItOn"
- [x] Tasarım düzenlemesi (dergi tarzı): Playfair Display + Inter, renk belirteçleri, açık/koyu tema (Ayarlar'da Sistem/Açık/Koyu, kalıcı), ortak bileşenler, sayfa geçişi; tanıtım dergi kapağı, giriş, ana, yükleme, sonuç, gardırop ekranları yenilendi — 360 px taşma testleri (TR/EN, açık/koyu)
- [x] Uygulama içi kamera (1. aşama): silüet rehberi, 3-2-1 geri sayım, Kullan/Tekrar çek, ön/arka kamera, izin reddi ve kamera yok ekranları, galeriye geçiş; Android/iOS izinleri — 92 test
- [x] Kamerayı gerçek telefonda ve tarayıcı kamerasıyla dene — 22 Aralık: Android APK ve iPhone Safari ([DEVICE_TESTS](evidence/DEVICE_TESTS_2026-12-22.md))
- [x] **Canlı dene** (neredeyse canlı): kamera açık, yandaki şeritten kıyafet seçilince ~1 sn'de bir önizleme (384×512, DPM-Solver++ 3 adım, iki istek üst üste), "Bu kareyi kaydet" tam kalite; HTTPS demo betiği `start_demo.ps1`
- [x] Canlı denemeyi iPhone'da HTTPS üzerinden dene — 22 Aralık: iPhone ve Android'de çalıştı, tam kaliteyle kaydet ~11,8 sn ([DEVICE_TESTS](evidence/DEVICE_TESTS_2026-12-22.md)). Önceki not: 17 Kasım: `start_demo.ps1` artık uygulama ve backend'i tek HTTPS adresinde (`https://<IP>:8443`, `tools/lan_server.py`) sunuyor; telefonda denenecek
- [x] DPM-Solver++'a geçiş: tam kalite 8 adım (8,2 → ~5 sn), önizleme 3 adım (~1 sn) — [PERFORMANCE.md](PERFORMANCE.md)
- [x] Tekrarlanan ve kullanılmayan kodu temizle (`splash_screen.dart` kopyası, 8 widget, eski görseller)

## 4. Hafta (24–30 Kasım) – Test ve dokümantasyon
- [x] Gerçek telefonda uçtan uca test (iPhone 15 Pro, Safari, kişisel erişim noktası üzerinden): giriş, manken + örnek kıyafet, kendi fotoğrafı, sonuç, gardırop, koyu tema, EN — hepsi çalıştı (~48 sn / deneme)
- [x] Bol/açık dış giyimde vücudun ince görünmesi incelendi: maskeyi siluete kırpmak denendi, iyileşme yok → bilinen sınır olarak belgelendi ([KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md))
- [x] Android release APK ile (kamera dahil) gerçek telefonda test — 22 Aralık, 10 senaryo geçti ([DEVICE_TESTS](evidence/DEVICE_TESTS_2026-12-22.md)). Yerel iOS derlemesi için Mac gerektiğinden iOS web (Safari) üzerinden test edildi. 17 Kasım: release APK derlendi (eski Supabase eklentileri `sign_in_with_apple` ve `app_links` için derleme düzeltmeleri), Ayarlar'a sunucu adresi eklendi; Android telefonda denenecek
- [x] Çevrimdışı demo modu (17 Kasım): sunucuya ulaşılamazsa hazır manken + örnek kıyafet için önceden üretilmiş sonuç gösterilir, sonuç ekranında "Örnek sonuç" etiketi; 60 çiftin 49'u (11'i gözle elendi, `backend/make_demo_results.py`)
- [x] Performans ölçümleri: kategori başına ~8 sn (şarjda), 48 karelik dönüş 111 sn, VRAM 3,7 GB — [PERFORMANCE.md](PERFORMANCE.md)
- [x] Mimari ve sıra diyagramları güncellendi (bileşenler, tek görsel, 360° dönüş, giriş/gardırop, veri modeli, kullanım senaryoları) — [ARCHITECTURE.md](../ARCHITECTURE.md)
- [x] Rapor taslağı (Claude Docs: özet, giriş, ilgili çalışmalar, sistem tasarımı + diyagram, yöntem, uygulama, test, sınırlılıklar, sonuç, kaynaklar) — kaynak künyeleri doğrulanacak, gerçek dönüş videosu sonuçları eklenecek

## Aralık başı – Teslim hazırlığı
- [ ] Rapor ve sunumun son hali
- [ ] Demo videosu
- [ ] Tampon süre

## Bilinçli olarak kapsam dışı bırakılanlar (raporda gerekçelendirilecek)
- **Tek fotoğraftan yeni açı / 3D üretimi:** insan yüzü ve kıyafet deseninde düşük kalite, 8 GB VRAM'e sığmıyor.
- **Video tabanlı 360° deneme:** kareler arası titreme, dakikalar süren işlem; demo için güvenilir değil.
