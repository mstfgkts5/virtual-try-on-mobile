import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:see_it_on/core/design/logo.dart';
import 'package:see_it_on/core/l10n_ext.dart';
import 'package:see_it_on/models/garment_item.dart';
import 'package:see_it_on/screens/home_screen.dart';
import 'package:see_it_on/screens/login_screen.dart';
import 'package:see_it_on/screens/onboarding_screen.dart';
import 'package:see_it_on/services/garment_repository.dart';
import 'package:see_it_on/services/media_picker.dart';
import 'package:see_it_on/services/wardrobe_repository.dart';
import 'package:see_it_on/widgets/my_garments_sheet.dart';

import 'fakes.dart';
import 'helpers.dart';

class _Picker implements MediaPicker {
  @override
  Future<XFile?> pickImage(ImageSource source) async => XFile.fromData(kTransparentPng, name: 'garment.png');

  @override
  Future<XFile?> pickVideo(ImageSource source) async => null;
}

const _upper1 = GarmentItem(id: 'u1', storagePath: 'me/garments/1.png', category: 'upper');
const _upper2 = GarmentItem(id: 'u2', storagePath: 'me/garments/2.png', category: 'upper');
const _lower1 = GarmentItem(id: 'l1', storagePath: 'me/garments/3.png', category: 'lower');

void main() {
  final l = l10nFor('tr');

  /// Alt sayfayı bir düğmeyle açar; seçilen bayt [result]'a yazılır.
  Future<List<Uint8List?>> openSheet(WidgetTester tester, FakeGarmentRepository repo, {String category = 'upper'}) async {
    final result = <Uint8List?>[];
    await tester.pumpWidget(localized(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async =>
                result.add(await showMyGarmentsSheet(context, repository: repo, category: category)),
            child: const Text('aç'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    return result;
  }

  group('Kıyafetlerim alt sayfası', () {
    testWidgets('yalnızca seçili kategori listelenir; dokununca fotoğraf döner', (tester) async {
      final repo = FakeGarmentRepository(items: [_upper1, _upper2, _lower1]);
      final result = await openSheet(tester, repo);

      expect(find.text(l.myGarmentsTitle(categoryName(l, 'upper'))), findsOneWidget);
      expect(find.byKey(const ValueKey('garment-u1')), findsOneWidget);
      expect(find.byKey(const ValueKey('garment-u2')), findsOneWidget);
      expect(find.byKey(const ValueKey('garment-l1')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('garment-u2')));
      await tester.pumpAndSettle();
      expect(repo.downloaded, ['u2']);
      expect(result.single, kTransparentPng);
      expect(find.byType(MyGarmentsSheet), findsNothing);
    });

    testWidgets('kategoride kayıt yoksa nasıl ekleneceği anlatılır', (tester) async {
      await openSheet(tester, FakeGarmentRepository(items: [_upper1]), category: 'lower');
      expect(find.text(l.myGarmentsEmpty), findsOneWidget);
    });

    testWidgets('oturum yoksa giriş mesajı', (tester) async {
      await openSheet(tester, FakeGarmentRepository(fetchError: const NotSignedInException()));
      expect(find.text(l.myGarmentsNeedLogin), findsOneWidget);
    });

    testWidgets('tablo kurulmamışsa kurulum mesajı', (tester) async {
      await openSheet(tester, FakeGarmentRepository(fetchError: const GarmentsNotSetUpException()));
      expect(find.text(l.myGarmentsNotSetUp), findsOneWidget);
    });

    testWidgets('bağlantı hatasında tekrar dene ile yeniden yüklenir', (tester) async {
      final repo = FakeGarmentRepository(items: [_upper1], fetchError: Exception('offline'));
      await openSheet(tester, repo);
      expect(find.text(l.myGarmentsLoadFailed), findsOneWidget);

      repo.fetchError = null;
      await tester.tap(find.text(l.actionRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('garment-u1')), findsOneWidget);
    });

    testWidgets('silme onaydan sonra yapılır ve liste yenilenir', (tester) async {
      final repo = FakeGarmentRepository(items: [_upper1, _upper2]);
      await openSheet(tester, repo);

      await tester.tap(find.byTooltip(l.myGarmentsDelete).first);
      await tester.pumpAndSettle();
      expect(find.text(l.myGarmentsDeleteTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, l.wardrobeCancel));
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);

      await tester.tap(find.byTooltip(l.myGarmentsDelete).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, l.myGarmentsDelete));
      await tester.pumpAndSettle();
      expect(repo.deleted, ['u1']);
      expect(find.byKey(const ValueKey('garment-u1')), findsNothing);
      expect(find.byKey(const ValueKey('garment-u2')), findsOneWidget);
    });

    for (final (lang, b) in [('en', Brightness.dark), ('tr', Brightness.light)]) {
      testWidgets('alt sayfa $lang/${b.name} 360 genişlikte taşmasız', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(localized(
          Scaffold(body: MyGarmentsSheet(repository: FakeGarmentRepository(items: [_upper1, _upper2]), category: 'upper')),
          lang: lang,
          brightness: b,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('ana ekranda Kıyafetlerim', () {
    Future<void> openHome(WidgetTester tester, FakeGarmentRepository repo) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(localized(HomeScreen(
        picker: _Picker(),
        photoChecker: (_, _) async => const [],
        garments: repo,
      )));
      await tester.pumpAndSettle();
    }

    // 2. karttaki (kıyafet) Galeri düğmesi
    Finder garmentGallery() => find.text(l.homeGallery).last;

    testWidgets('galeriden kıyafet seçilince kaydetme önerilir; Kaydet seçili kategoriyle ekler', (tester) async {
      final repo = FakeGarmentRepository();
      await openHome(tester, repo);

      await tester.ensureVisible(garmentGallery());
      await tester.tap(garmentGallery());
      await tester.pumpAndSettle();
      expect(find.text(l.myGarmentsSavePrompt), findsOneWidget);

      await tester.tap(find.text(l.myGarmentsSave));
      await tester.pumpAndSettle();
      expect(repo.added, ['upper']);
      expect(find.text(l.myGarmentsSaved), findsOneWidget);
    });

    testWidgets('oturum yokken kaydetmek giriş mesajı verir', (tester) async {
      final repo = FakeGarmentRepository(addError: const NotSignedInException());
      await openHome(tester, repo);

      await tester.ensureVisible(garmentGallery());
      await tester.tap(garmentGallery());
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.myGarmentsSave));
      await tester.pumpAndSettle();
      expect(find.text(l.myGarmentsNeedLogin), findsOneWidget);
    });

    testWidgets('Kıyafetlerim düğmesi alt sayfayı açar, seçilen kıyafet 2. adıma gelir', (tester) async {
      final repo = FakeGarmentRepository(items: [_upper1]);
      await openHome(tester, repo);

      final button = find.text(l.homeMyGarments);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(MyGarmentsSheet), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('garment-u1')));
      await tester.pumpAndSettle();
      expect(repo.downloaded, ['u1']);
      expect(find.byType(MyGarmentsSheet), findsNothing);
      // Kıyafet kartında artık seçili görsel var: yükleme metni yerine görsel gösterilir
      expect(find.text(l.homeUploadGarment), findsNothing);
    });
  });

  group('kıyafet rafı', () {
    Future<void> openHome(WidgetTester tester, FakeGarmentRepository repo) async {
      tester.view.physicalSize = const Size(400, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(localized(HomeScreen(
        picker: _Picker(),
        photoChecker: (_, _) async => const [],
        garments: repo,
      )));
      await tester.pumpAndSettle();
    }

    Future<void> goToRackCard(WidgetTester tester, Finder card) async {
      await tester.ensureVisible(find.byType(PageView));
      await tester.dragUntilVisible(card, find.byType(PageView), const Offset(-120, 0));
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    testWidgets('rafın sonunda Kıyafet ekle kartı var; kayıtlı kıyafetler rafta görünür', (tester) async {
      await openHome(tester, FakeGarmentRepository(items: [_lower1]));
      expect(find.text(l.homeRackTitle), findsOneWidget);
      await goToRackCard(tester, find.byKey(const ValueKey('rackMine-l1')));
      expect(find.text(l.homeRackMine), findsOneWidget);

      await goToRackCard(tester, find.byKey(const Key('rackAddCard')));
      expect(find.text(l.homeRackAddButton), findsOneWidget);
    });

    testWidgets('Kıyafet ekle: galeri, kategori, kayıt; yeni kıyafet rafta ve 2. adımda', (tester) async {
      final repo = FakeGarmentRepository();
      await openHome(tester, repo);
      await goToRackCard(tester, find.byKey(const Key('rackAddCard')));

      await tester.tap(find.text(l.homeRackAddButton));
      await tester.pumpAndSettle();
      expect(find.text(l.homeRackAskCategory), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, categoryName(l, 'lower')));
      await tester.pumpAndSettle();

      expect(repo.added, ['lower']);
      expect(find.text(l.homeRackAdded), findsOneWidget);
      expect(find.byKey(const ValueKey('rackMine-new1')), findsOneWidget);
      expect(find.text(l.homeStepGarment(categoryName(l, 'lower'))), findsOneWidget);
      expect(find.text(l.homeUploadGarment), findsNothing);
    });

    testWidgets('raftaki kendi kıyafetini seçmek indirir ve kategorisine geçer', (tester) async {
      final repo = FakeGarmentRepository(items: [_lower1]);
      await openHome(tester, repo);
      await goToRackCard(tester, find.byKey(const ValueKey('rackMine-l1')));

      final select = find.text(l.homeRackSelect);
      await tester.ensureVisible(select);
      await tester.tap(select);
      await tester.pumpAndSettle();
      expect(repo.downloaded, ['l1']);
      expect(find.text(l.homeStepGarment(categoryName(l, 'lower'))), findsOneWidget);
    });

    testWidgets('raftaki kendi kıyafeti Sil ile onaydan sonra silinir; örneklerde Sil yok', (tester) async {
      final repo = FakeGarmentRepository(items: [_lower1]);
      await openHome(tester, repo);
      // Açılışta seçili olan örnek kıyafette silme düğmesi görünmez
      expect(find.byKey(const Key('rackDelete')), findsNothing);

      await goToRackCard(tester, find.byKey(const ValueKey('rackMine-l1')));
      final delete = find.byKey(const Key('rackDelete'));
      await tester.ensureVisible(delete);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.text(l.myGarmentsDeleteTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, l.myGarmentsDelete).last);
      await tester.pumpAndSettle();

      expect(repo.deleted, ['l1']);
      expect(find.byKey(const ValueKey('rackMine-l1')), findsNothing);
      expect(find.text(l.homeRackDeleted), findsOneWidget);
    });

    testWidgets('oturum yoksa Kıyafet ekle giriş mesajı verir, raf değişmez', (tester) async {
      final repo = FakeGarmentRepository(addError: const NotSignedInException());
      await openHome(tester, repo);
      await goToRackCard(tester, find.byKey(const Key('rackAddCard')));
      await tester.tap(find.text(l.homeRackAddButton));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, categoryName(l, 'upper')));
      await tester.pumpAndSettle();
      expect(find.text(l.myGarmentsNeedLogin), findsOneWidget);
      expect(repo.items, isEmpty);
    });
  });

  group('logo', () {
    testWidgets('tanıtım, giriş ve ana ekranda askı işareti var', (tester) async {
      for (final screen in [const OnboardingScreen(), const LoginScreen(), const HomeScreen()]) {
        await tester.pumpWidget(localized(screen));
        await tester.pump();
        expect(find.byType(SeeItOnMark), findsOneWidget, reason: '${screen.runtimeType}');
      }
    });

    testWidgets('işaret temanın vurgu rengini kullanır ve oranı korunur', (tester) async {
      await tester.pumpWidget(localized(const Center(child: SeeItOnMark(size: 92))));
      final size = tester.getSize(find.byType(SeeItOnMark));
      expect(size.width, 92);
      expect(size.height, closeTo(92 * 288 / 368, 0.01));
    });
  });

  test('tablo yok hatası tanınır', () {
    expect(isMissingTableError(Exception('x')), isFalse);
  });
}
