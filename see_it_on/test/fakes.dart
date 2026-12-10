import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:see_it_on/models/garment_item.dart';
import 'package:see_it_on/models/wardrobe_item.dart';
import 'package:see_it_on/services/garment_repository.dart';
import 'package:see_it_on/services/wardrobe_repository.dart';

class FakeWardrobeRepository implements WardrobeRepository {
  FakeWardrobeRepository({this.email = 'a@b.co', List<WardrobeItem>? items, this.failFetch = false})
      : items = items ?? [];

  final String? email;
  final List<WardrobeItem> items;
  bool failFetch;

  /// Verilirse fetch() bu tamamlanana kadar bekler (yenileme sırasındaki görünümü test etmek için).
  Completer<void>? gate;
  final deleted = <String>[];
  final added = <String>[]; // eklenen kategoriler
  int deleteAccountCalls = 0;
  bool failDeleteAccount = false;

  @override
  String? get currentUserEmail => email;

  @override
  Future<List<WardrobeItem>> fetch() async {
    if (gate != null) await gate!.future;
    if (failFetch) throw Exception('offline');
    return List.of(items);
  }

  @override
  Future<void> add(Uint8List pngBytes, String category) async {
    if (email == null) throw const NotSignedInException();
    added.add(category);
  }

  @override
  Future<void> delete(WardrobeItem item) async {
    deleted.add(item.id);
    items.removeWhere((i) => i.id == item.id);
  }

  @override
  Future<void> deleteAccount() async {
    deleteAccountCalls++;
    if (failDeleteAccount) throw Exception('offline');
    items.clear();
  }
}

/// Sahte "Kıyafetlerim" deposu: ağ yok, küçük resimler bellekten.
class FakeGarmentRepository implements GarmentRepository {
  FakeGarmentRepository({List<GarmentItem>? items, this.fetchError, this.addError})
      : items = items ?? [];

  final List<GarmentItem> items;
  Object? fetchError;
  Object? addError;
  final added = <String>[]; // eklenen kategoriler
  final deleted = <String>[];
  final downloaded = <String>[];


  @override
  Future<List<GarmentItem>> fetch() async {
    if (fetchError != null) throw fetchError!;
    return List.of(items);
  }

  @override
  Future<void> add(Uint8List imageBytes, String category) async {
    if (addError != null) throw addError!;
    added.add(category);
    final id = 'new${added.length}';
    items.insert(0, GarmentItem(id: id, storagePath: 'me/garments/$id.png', category: category));
  }

  @override
  Future<Uint8List> download(GarmentItem item) async {
    downloaded.add(item.id);
    return kTransparentPng; // geçerli görsel: ana ekran kartta gösterebilsin
  }

  @override
  Future<void> delete(GarmentItem item) async {
    deleted.add(item.id);
    items.removeWhere((g) => g.id == item.id);
  }

  @override
  ImageProvider thumbnail(GarmentItem item) => MemoryImage(kTransparentPng);
}
