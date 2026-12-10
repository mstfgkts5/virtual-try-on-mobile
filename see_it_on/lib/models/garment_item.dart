/// Kullanıcının "Kıyafetlerim" listesine kaydettiği kendi kıyafet fotoğrafı (Supabase `garments` satırı).
/// Görsel `wardrobe_images` deposunda `<kullanıcı-id>/garments/<zaman>.png` yolundadır.
class GarmentItem {
  final String id;
  final String storagePath;
  final String category; // 'upper', 'lower', 'overall'
  final DateTime? createdAt;

  /// Görüntülemek için kısa ömürlü imzalı adres; imzalanamadıysa null.
  final String? displayUrl;

  const GarmentItem({
    required this.id,
    required this.storagePath,
    this.category = 'upper',
    this.createdAt,
    this.displayUrl,
  });

  static const folder = 'garments';

  GarmentItem withDisplayUrl(String url) =>
      GarmentItem(id: id, storagePath: storagePath, category: category, createdAt: createdAt, displayUrl: url);

  factory GarmentItem.fromRow(Map<String, dynamic> row) {
    final created = row['created_at'];
    return GarmentItem(
      id: '${row['id']}',
      storagePath: row['storage_path'] as String? ?? '',
      category: row['category'] as String? ?? 'upper',
      createdAt: created is String ? DateTime.tryParse(created) : null,
    );
  }
}
