import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/garment_item.dart';
import '../models/wardrobe_item.dart';
import 'wardrobe_repository.dart';

/// "Kıyafetlerim": kullanıcının kendi kıyafet fotoğrafları. Ekranlar bu soyut tipe bağlıdır;
/// testlerde sahte depo verilir.
abstract class GarmentRepository {
  /// Kullanıcının kayıtlı kıyafetleri, en yeni önce.
  Future<List<GarmentItem>> fetch();

  /// Fotoğrafı kaydeder. Oturum yoksa [NotSignedInException], tablo kurulmamışsa
  /// [GarmentsNotSetUpException] fırlatır.
  Future<void> add(Uint8List imageBytes, String category);

  /// Denemede kullanmak için fotoğrafın kendisi.
  Future<Uint8List> download(GarmentItem item);

  Future<void> delete(GarmentItem item);

  /// Listede küçük resim olarak gösterilecek görsel.
  ImageProvider thumbnail(GarmentItem item);
}

/// `garments` tablosu henüz kurulmadıysa (supabase/setup_garments.sql çalıştırılmadıysa) fırlatılır.
class GarmentsNotSetUpException implements Exception {
  const GarmentsNotSetUpException();
}

/// PostgREST'in "tablo yok" hataları: 42P01 (Postgres), PGRST205 (şema önbelleğinde tablo yok).
bool isMissingTableError(Object error) =>
    error is PostgrestException &&
    (error.code == '42P01' || error.code == 'PGRST205' || error.message.contains("'public.garments'"));

class SupabaseGarmentRepository implements GarmentRepository {
  SupabaseGarmentRepository([SupabaseClient? client]) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Kaydedilen fotoğrafın uzun kenarı; model zaten 768×1024 ile çalışır, büyüğü yer kaplar.
  static const maxSide = 1024;

  late final _storage = _client.storage.from(WardrobeItem.bucket);

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      if (isMissingTableError(e)) throw const GarmentsNotSetUpException();
      rethrow;
    }
  }

  @override
  Future<List<GarmentItem>> fetch() => _guard(() async {
        final user = _client.auth.currentUser;
        if (user == null) throw const NotSignedInException();
        final rows = await _client
            .from('garments')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);
        final items =
            (rows as List).map((r) => GarmentItem.fromRow(Map<String, dynamic>.from(r as Map))).toList();
        return Future.wait(items.map(_signed));
      });

  Future<GarmentItem> _signed(GarmentItem item) async {
    try {
      final url = await _storage.createSignedUrl(item.storagePath, SupabaseWardrobeRepository.signedUrlSeconds);
      return item.withDisplayUrl(url);
    } catch (e) {
      debugPrint('[Garments] İmzalı URL alınamadı: $e');
      return item;
    }
  }

  @override
  Future<void> add(Uint8List imageBytes, String category) => _guard(() async {
        final user = _client.auth.currentUser;
        if (user == null) throw const NotSignedInException();
        final png = await shrinkToPng(imageBytes, maxSide);
        // Klasörün ilk parçası kullanıcı kimliği: depo kuralları yazmayı buna göre kısıtlar
        final path = '${user.id}/${GarmentItem.folder}/${DateTime.now().millisecondsSinceEpoch}.png';
        await _storage.uploadBinary(path, png, fileOptions: const FileOptions(contentType: 'image/png'));
        try {
          await _client.from('garments').insert({'user_id': user.id, 'category': category, 'storage_path': path});
        } catch (_) {
          // Satır eklenemediyse (ör. tablo yok) depoda sahipsiz dosya bırakma
          await _storage.remove([path]).catchError((_) => <FileObject>[]);
          rethrow;
        }
      });

  @override
  Future<Uint8List> download(GarmentItem item) => _storage.download(item.storagePath);

  @override
  Future<void> delete(GarmentItem item) => _guard(() async {
        final deleted = await _client.from('garments').delete().eq('id', item.id).select('id');
        ensureDeleted(deleted as List);
        try {
          await _storage.remove([item.storagePath]);
        } catch (e) {
          debugPrint('[Garments] Dosya silinemedi: $e');
        }
      });

  @override
  ImageProvider thumbnail(GarmentItem item) {
    final url = item.displayUrl;
    // İmzalı adres alınamadıysa boş görsel; liste yine açılır, dokununca indirilir
    return url == null ? MemoryImage(kTransparentPng) : NetworkImage(url);
  }
}

/// Fotoğrafı uzun kenarı en fazla [maxSide] olacak biçimde küçültüp PNG yapar.
/// Çözülemezse (desteklenmeyen biçim) gelen bayt değişmeden döner.
Future<Uint8List> shrinkToPng(Uint8List bytes, int maxSide) async {
  try {
    final probe = await ui.instantiateImageCodec(bytes);
    final first = (await probe.getNextFrame()).image;
    final w = first.width, h = first.height;
    first.dispose();
    final scale = w > h ? maxSide / w : maxSide / h;
    final codec = scale < 1
        ? await ui.instantiateImageCodec(bytes, targetWidth: (w * scale).round(), targetHeight: (h * scale).round())
        : await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data == null ? bytes : data.buffer.asUint8List();
  } catch (e) {
    debugPrint('[Garments] Küçültülemedi, olduğu gibi kaydediliyor: $e');
    return bytes;
  }
}

/// 1×1 saydam PNG (görsel adresi yokken yer tutucu).
final kTransparentPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
  0x42, 0x60, 0x82,
]);
