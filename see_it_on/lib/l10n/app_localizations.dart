import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'SeeItOn'**
  String get appName;

  /// No description provided for @homeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stüdyo Kabin'**
  String get homeTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'DİL'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamanın dili. Seçimin bu cihazda hatırlanır.'**
  String get settingsLanguageHint;

  /// No description provided for @settingsLanguageTr.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @onboardingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Her Kıyafeti\nAnında Dene'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafını yükle, bir kıyafet seç ve saniyeler içinde üzerinde gerçekçi görünümünü izle.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingStart.
  ///
  /// In tr, this message translates to:
  /// **'Hemen Başla'**
  String get onboardingStart;

  /// No description provided for @onboardingHaveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? '**
  String get onboardingHaveAccount;

  /// No description provided for @loginTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Hoş Geldin'**
  String get loginTitle;

  /// No description provided for @signupTitle.
  ///
  /// In tr, this message translates to:
  /// **'SeeItOn\'a Katıl'**
  String get signupTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Dijital gardırobuna erişmek için giriş yap.'**
  String get loginSubtitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetleri üzerinde denemeye başlamak için hesap oluştur.'**
  String get signupSubtitle;

  /// No description provided for @loginEmailHint.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresi'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get loginPasswordHint;

  /// No description provided for @loginButton.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get loginButton;

  /// No description provided for @signupButton.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get signupButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? '**
  String get loginNoAccount;

  /// No description provided for @loginHaveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? '**
  String get loginHaveAccount;

  /// No description provided for @loginSkipDev.
  ///
  /// In tr, this message translates to:
  /// **'Girişi atla (geliştirici modu)'**
  String get loginSkipDev;

  /// No description provided for @loginMissingFields.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen e-posta ve şifrenizi girin.'**
  String get loginMissingFields;

  /// No description provided for @errorUnexpected.
  ///
  /// In tr, this message translates to:
  /// **'Beklenmeyen bir hata oluştu.'**
  String get errorUnexpected;

  /// No description provided for @homeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kendi stilini saniyeler içinde oluştur.'**
  String get homeSubtitle;

  /// No description provided for @homeWhatToTry.
  ///
  /// In tr, this message translates to:
  /// **'NE DENEMEK İSTİYORSUN?'**
  String get homeWhatToTry;

  /// No description provided for @categoryUpper.
  ///
  /// In tr, this message translates to:
  /// **'Üst Giyim'**
  String get categoryUpper;

  /// No description provided for @categoryLower.
  ///
  /// In tr, this message translates to:
  /// **'Alt Giyim'**
  String get categoryLower;

  /// No description provided for @categoryOverall.
  ///
  /// In tr, this message translates to:
  /// **'Tam Kıyafet'**
  String get categoryOverall;

  /// No description provided for @categoryUpperHint.
  ///
  /// In tr, this message translates to:
  /// **'Tişört, gömlek, kazak, ceket\nveya hırka fotoğrafı'**
  String get categoryUpperHint;

  /// No description provided for @categoryLowerHint.
  ///
  /// In tr, this message translates to:
  /// **'Pantolon, etek veya şort fotoğrafı. Şort/kısa etek için\nüzerinde kısa kıyafet olan bir fotoğraf daha iyi sonuç verir'**
  String get categoryLowerHint;

  /// No description provided for @categoryOverallHint.
  ///
  /// In tr, this message translates to:
  /// **'Elbise veya tulum\nfotoğrafı (tam boy kişi fotoğrafı önerilir)'**
  String get categoryOverallHint;

  /// No description provided for @homeStepPerson.
  ///
  /// In tr, this message translates to:
  /// **'ADIM 1  •  Kendi Fotoğrafın'**
  String get homeStepPerson;

  /// No description provided for @homeStepGarment.
  ///
  /// In tr, this message translates to:
  /// **'ADIM 2  •  {category}'**
  String homeStepGarment(String category);

  /// No description provided for @homeUploadPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf Yükle'**
  String get homeUploadPhoto;

  /// No description provided for @homeUploadPhotoHint.
  ///
  /// In tr, this message translates to:
  /// **'Net bir boy aynası selfie\'si\nveya düz durduğunuz bir fotoğraf'**
  String get homeUploadPhotoHint;

  /// No description provided for @homeUploadGarment.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet Yükle'**
  String get homeUploadGarment;

  /// No description provided for @homeGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeri'**
  String get homeGallery;

  /// No description provided for @homeCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get homeCamera;

  /// No description provided for @homeMannequin.
  ///
  /// In tr, this message translates to:
  /// **'Manken'**
  String get homeMannequin;

  /// No description provided for @homeSample.
  ///
  /// In tr, this message translates to:
  /// **'Örnek'**
  String get homeSample;

  /// No description provided for @homeTryOn.
  ///
  /// In tr, this message translates to:
  /// **'Üzerimde Gör'**
  String get homeTryOn;

  /// No description provided for @homeTryOnBadge.
  ///
  /// In tr, this message translates to:
  /// **'Try On'**
  String get homeTryOnBadge;

  /// No description provided for @homeNeedPerson.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen önce kendi fotoğrafınızı (Adım 1) yükleyin!'**
  String get homeNeedPerson;

  /// No description provided for @homeNeedGarment.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen denemek istediğiniz kıyafeti (Adım 2) seçin!'**
  String get homeNeedGarment;

  /// No description provided for @homeRackTitle.
  ///
  /// In tr, this message translates to:
  /// **'KIYAFET RAFI'**
  String get homeRackTitle;

  /// No description provided for @homeRackSelect.
  ///
  /// In tr, this message translates to:
  /// **'BU PARÇAYI SEÇ'**
  String get homeRackSelect;

  /// No description provided for @homeRackSelected.
  ///
  /// In tr, this message translates to:
  /// **'{garment} seçildi. Şimdi fotoğrafını ekle ve \"Üzerimde Gör\"e bas.'**
  String homeRackSelected(String garment);

  /// No description provided for @homeSamplePickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Örnek {category}'**
  String homeSamplePickerTitle(String category);

  /// No description provided for @homeMannequinPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hazır Manken Seç'**
  String get homeMannequinPickerTitle;

  /// No description provided for @homeMannequinPickerHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendi fotoğrafın yerine bir bedeni seçerek dene.'**
  String get homeMannequinPickerHint;

  /// No description provided for @navTryOn.
  ///
  /// In tr, this message translates to:
  /// **'DENE'**
  String get navTryOn;

  /// No description provided for @navWardrobe.
  ///
  /// In tr, this message translates to:
  /// **'GARDIROP'**
  String get navWardrobe;

  /// No description provided for @navProfile.
  ///
  /// In tr, this message translates to:
  /// **'PROFİL'**
  String get navProfile;

  /// No description provided for @mannequinWomen.
  ///
  /// In tr, this message translates to:
  /// **'Kadın {size}'**
  String mannequinWomen(String size);

  /// No description provided for @mannequinMen.
  ///
  /// In tr, this message translates to:
  /// **'Erkek {size}'**
  String mannequinMen(String size);

  /// No description provided for @garmentBlazer.
  ///
  /// In tr, this message translates to:
  /// **'Ekose Blazer'**
  String get garmentBlazer;

  /// No description provided for @garmentJeans.
  ///
  /// In tr, this message translates to:
  /// **'Mavi Kot'**
  String get garmentJeans;

  /// No description provided for @garmentChino.
  ///
  /// In tr, this message translates to:
  /// **'Bej Chino'**
  String get garmentChino;

  /// No description provided for @garmentTrousers.
  ///
  /// In tr, this message translates to:
  /// **'Lacivert Pantolon'**
  String get garmentTrousers;

  /// No description provided for @garmentSkirt.
  ///
  /// In tr, this message translates to:
  /// **'Pliseli Etek'**
  String get garmentSkirt;

  /// No description provided for @garmentShorts.
  ///
  /// In tr, this message translates to:
  /// **'Kot Şort'**
  String get garmentShorts;

  /// No description provided for @categoryBadgeUpper.
  ///
  /// In tr, this message translates to:
  /// **'ÜST GİYİM'**
  String get categoryBadgeUpper;

  /// No description provided for @categoryBadgeLower.
  ///
  /// In tr, this message translates to:
  /// **'ALT GİYİM'**
  String get categoryBadgeLower;

  /// No description provided for @categoryBadgeOverall.
  ///
  /// In tr, this message translates to:
  /// **'TAM KIYAFET'**
  String get categoryBadgeOverall;

  /// No description provided for @loadingEngine.
  ///
  /// In tr, this message translates to:
  /// **'CATVTON • YEREL GPU'**
  String get loadingEngine;

  /// No description provided for @loadingProgress.
  ///
  /// In tr, this message translates to:
  /// **'İLERLEME: {percent}%'**
  String loadingProgress(String percent);

  /// No description provided for @loadingModelRunning.
  ///
  /// In tr, this message translates to:
  /// **'DİFÜZYON MODELİ ÇALIŞIYOR'**
  String get loadingModelRunning;

  /// No description provided for @loadingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet giydiriliyor •'**
  String get loadingTitle;

  /// No description provided for @loadingEta.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini süre ~15 sn'**
  String get loadingEta;

  /// No description provided for @loadingFinalTouches.
  ///
  /// In tr, this message translates to:
  /// **'Son rötuşlar...'**
  String get loadingFinalTouches;

  /// No description provided for @loadingProcessing.
  ///
  /// In tr, this message translates to:
  /// **'İşleniyor...'**
  String get loadingProcessing;

  /// No description provided for @loadingStepMask.
  ///
  /// In tr, this message translates to:
  /// **'Vücut Maskesi'**
  String get loadingStepMask;

  /// No description provided for @loadingStepMaskDesc.
  ///
  /// In tr, this message translates to:
  /// **'DensePose + SCHP ile giydirilecek bölge bulunur'**
  String get loadingStepMaskDesc;

  /// No description provided for @loadingStepDiffusion.
  ///
  /// In tr, this message translates to:
  /// **'Difüzyon (8 adım)'**
  String get loadingStepDiffusion;

  /// No description provided for @loadingStepDiffusionDesc.
  ///
  /// In tr, this message translates to:
  /// **'CatVTON kıyafeti kişinin üzerine çizer'**
  String get loadingStepDiffusionDesc;

  /// No description provided for @loadingStepBlend.
  ///
  /// In tr, this message translates to:
  /// **'Birleştirme'**
  String get loadingStepBlend;

  /// No description provided for @loadingStepBlendDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yüz ve arka plan orijinal fotoğraftan korunur'**
  String get loadingStepBlendDesc;

  /// No description provided for @statusDone.
  ///
  /// In tr, this message translates to:
  /// **'TAMAM'**
  String get statusDone;

  /// No description provided for @statusProcessing.
  ///
  /// In tr, this message translates to:
  /// **'İŞLENİYOR'**
  String get statusProcessing;

  /// No description provided for @statusQueued.
  ///
  /// In tr, this message translates to:
  /// **'SIRADA'**
  String get statusQueued;

  /// No description provided for @loadingCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get loadingCancel;

  /// No description provided for @loadingFailed.
  ///
  /// In tr, this message translates to:
  /// **'Giydirme işlemi başarısız: {reason}'**
  String loadingFailed(String reason);

  /// No description provided for @errorTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu çok uzun süre yanıt vermedi. Lütfen tekrar deneyin.'**
  String get errorTimeout;

  /// No description provided for @errorBackendOffline.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zeka sunucusuna ulaşılamıyor. Backend açık mı?'**
  String get errorBackendOffline;

  /// No description provided for @errorServer.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu hatası ({code})'**
  String errorServer(String code);

  /// No description provided for @resultTitle.
  ///
  /// In tr, this message translates to:
  /// **'{category} Sonucu'**
  String resultTitle(String category);

  /// No description provided for @resultOverline.
  ///
  /// In tr, this message translates to:
  /// **'STÜDYO KARŞILAŞTIRMA'**
  String get resultOverline;

  /// No description provided for @resultHeading.
  ///
  /// In tr, this message translates to:
  /// **'Kombin Sonucu'**
  String get resultHeading;

  /// No description provided for @resultSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Sanal giydirme sonucunu inceleyin ve detayları karşılaştırın.'**
  String get resultSubtitle;

  /// No description provided for @resultTabSplit.
  ///
  /// In tr, this message translates to:
  /// **'Sürgü'**
  String get resultTabSplit;

  /// No description provided for @resultTabSide.
  ///
  /// In tr, this message translates to:
  /// **'Yan Yana'**
  String get resultTabSide;

  /// No description provided for @resultTabFade.
  ///
  /// In tr, this message translates to:
  /// **'Geçiş'**
  String get resultTabFade;

  /// No description provided for @resultBefore.
  ///
  /// In tr, this message translates to:
  /// **'• ÖNCE'**
  String get resultBefore;

  /// No description provided for @resultAfter.
  ///
  /// In tr, this message translates to:
  /// **'✨ SONRA'**
  String get resultAfter;

  /// No description provided for @resultFullScreen.
  ///
  /// In tr, this message translates to:
  /// **'Tam Ekran'**
  String get resultFullScreen;

  /// No description provided for @resultSaveToGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriye kaydet'**
  String get resultSaveToGallery;

  /// No description provided for @resultDetails.
  ///
  /// In tr, this message translates to:
  /// **'İşlem Detayları'**
  String get resultDetails;

  /// No description provided for @resultEngine.
  ///
  /// In tr, this message translates to:
  /// **'CatVTON • Yerel GPU'**
  String get resultEngine;

  /// No description provided for @resultRenderTime.
  ///
  /// In tr, this message translates to:
  /// **'İşlem Süresi'**
  String get resultRenderTime;

  /// No description provided for @resultSeconds.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String resultSeconds(String seconds);

  /// No description provided for @resultRenderTimeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yerel ekran kartında ölçülen süre'**
  String get resultRenderTimeDesc;

  /// No description provided for @resultCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get resultCategory;

  /// No description provided for @resultCategoryDesc.
  ///
  /// In tr, this message translates to:
  /// **'Modelin giydirdiği bölge'**
  String get resultCategoryDesc;

  /// No description provided for @resultSaving.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor...'**
  String get resultSaving;

  /// No description provided for @resultAddToWardrobe.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve Gardıroba Ekle'**
  String get resultAddToWardrobe;

  /// No description provided for @resultNeedLogin.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen önce giriş yapın.'**
  String get resultNeedLogin;

  /// No description provided for @resultWardrobeSaved.
  ///
  /// In tr, this message translates to:
  /// **'✨ Kombin gardırobuna başarıyla eklendi!'**
  String get resultWardrobeSaved;

  /// No description provided for @resultWardrobeError.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilirken hata oluştu: {reason}'**
  String resultWardrobeError(String reason);

  /// No description provided for @resultGallerySaved.
  ///
  /// In tr, this message translates to:
  /// **'Görsel galeriye kaydedildi.'**
  String get resultGallerySaved;

  /// No description provided for @resultGalleryWeb.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcıda galeri yok; Paylaş butonunu ya da tam ekranda sağ tık → kaydet kullanın.'**
  String get resultGalleryWeb;

  /// No description provided for @resultGalleryFailed.
  ///
  /// In tr, this message translates to:
  /// **'Görsel kaydedilemedi.'**
  String get resultGalleryFailed;

  /// No description provided for @resultShareText.
  ///
  /// In tr, this message translates to:
  /// **'SeeItOn ile oluşturduğum yapay zeka destekli sanal kombinimi incele! ✨ #SeeItOn #SanalKabin'**
  String get resultShareText;

  /// No description provided for @wardrobeTitle.
  ///
  /// In tr, this message translates to:
  /// **'GARDIROBUM'**
  String get wardrobeTitle;

  /// No description provided for @wardrobeCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Henüz kombin yok} other{{count} kayıtlı kombin}}'**
  String wardrobeCount(int count);

  /// No description provided for @wardrobeDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{days, plural, =0{Bugün} =1{Dün} other{{days} gün önce}}'**
  String wardrobeDaysAgo(int days);

  /// No description provided for @wardrobeEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gardırobun boş'**
  String get wardrobeEmptyTitle;

  /// No description provided for @wardrobeEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir kombin dene, sonuç ekranında \"Gardıroba Ekle\"ye bas; burada görünsün.'**
  String get wardrobeEmptyBody;

  /// No description provided for @wardrobeEmptyCta.
  ///
  /// In tr, this message translates to:
  /// **'Kombin Dene'**
  String get wardrobeEmptyCta;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailTaken.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta adresiyle zaten bir hesap var. Giriş yapmayı dene.'**
  String get authErrorEmailTaken;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 6 karakter olmalı.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorNetwork.
  ///
  /// In tr, this message translates to:
  /// **'İnternet bağlantısı yok ya da sunucuya ulaşılamıyor.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorPasswordTooShort.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 6 karakter olmalı.'**
  String get authErrorPasswordTooShort;

  /// No description provided for @loginShowPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get loginHidePassword;

  /// No description provided for @settingsAccount.
  ///
  /// In tr, this message translates to:
  /// **'HESAP'**
  String get settingsAccount;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In tr, this message translates to:
  /// **'{email} olarak giriş yapıldı'**
  String settingsSignedInAs(String email);

  /// No description provided for @settingsSignOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get settingsSignOut;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yapıldı. Lütfen biraz bekleyip tekrar dene.'**
  String get authErrorRateLimit;

  /// No description provided for @wardrobeHeading.
  ///
  /// In tr, this message translates to:
  /// **'Kombinlerin'**
  String get wardrobeHeading;

  /// No description provided for @wardrobeFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get wardrobeFilterAll;

  /// No description provided for @wardrobeSignInTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gardırobun seni bekliyor'**
  String get wardrobeSignInTitle;

  /// No description provided for @wardrobeSignInBody.
  ///
  /// In tr, this message translates to:
  /// **'Denediğin kombinleri kaydetmek ve burada görmek için giriş yap.'**
  String get wardrobeSignInBody;

  /// No description provided for @wardrobeLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Gardırop yüklenemedi. İnternet bağlantını kontrol et.'**
  String get wardrobeLoadError;

  /// No description provided for @wardrobeRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get wardrobeRetry;

  /// No description provided for @wardrobeShare.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get wardrobeShare;

  /// No description provided for @wardrobeDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get wardrobeDelete;

  /// No description provided for @wardrobeDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kombin silinsin mi?'**
  String get wardrobeDeleteTitle;

  /// No description provided for @wardrobeDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu kombin gardırobundan kalıcı olarak silinecek.'**
  String get wardrobeDeleteBody;

  /// No description provided for @wardrobeDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get wardrobeDeleteConfirm;

  /// No description provided for @wardrobeCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get wardrobeCancel;

  /// No description provided for @wardrobeDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Kombin silindi.'**
  String get wardrobeDeleted;

  /// No description provided for @wardrobeDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kombin silinemedi. Tekrar dene.'**
  String get wardrobeDeleteFailed;

  /// No description provided for @wardrobeShareFailed.
  ///
  /// In tr, this message translates to:
  /// **'Görsel paylaşılamadı.'**
  String get wardrobeShareFailed;

  /// No description provided for @settingsAppearance.
  ///
  /// In tr, this message translates to:
  /// **'GÖRÜNÜM'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get settingsThemeDark;

  /// No description provided for @onboardingIssue.
  ///
  /// In tr, this message translates to:
  /// **'No. 01 — Sanal Kabin'**
  String get onboardingIssue;

  /// No description provided for @resultCaption.
  ///
  /// In tr, this message translates to:
  /// **'{category} — {seconds} sn, yerel GPU'**
  String resultCaption(String category, String seconds);

  /// No description provided for @cameraHint.
  ///
  /// In tr, this message translates to:
  /// **'Tam boy görün, kollar hafif açık'**
  String get cameraHint;

  /// No description provided for @cameraUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullan'**
  String get cameraUse;

  /// No description provided for @cameraRetake.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar çek'**
  String get cameraRetake;

  /// No description provided for @cameraSwitch.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayı değiştir'**
  String get cameraSwitch;

  /// No description provided for @cameraDenied.
  ///
  /// In tr, this message translates to:
  /// **'Kamera izni verilmedi.'**
  String get cameraDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda kamera bulunamadı.'**
  String get cameraUnavailable;

  /// No description provided for @cameraUseGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get cameraUseGallery;

  /// No description provided for @cameraCapture.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf çek'**
  String get cameraCapture;

  /// No description provided for @cameraClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get cameraClose;

  /// No description provided for @spinTitle.
  ///
  /// In tr, this message translates to:
  /// **'360° Dönüş'**
  String get spinTitle;

  /// No description provided for @spinProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} kare hazır'**
  String spinProgress(int done, int total);

  /// No description provided for @spinEta.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık {minutes} dk kaldı'**
  String spinEta(int minutes);

  /// No description provided for @spinPlay.
  ///
  /// In tr, this message translates to:
  /// **'Döndür'**
  String get spinPlay;

  /// No description provided for @spinStop.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get spinStop;

  /// No description provided for @spinDragHint.
  ///
  /// In tr, this message translates to:
  /// **'Döndürmek için sağa sola kaydır'**
  String get spinDragHint;

  /// No description provided for @spinFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dönüş oluşturulamadı: {reason}'**
  String spinFailed(String reason);

  /// No description provided for @spinCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İşlem iptal edildi.'**
  String get spinCancelled;

  /// No description provided for @spinStarting.
  ///
  /// In tr, this message translates to:
  /// **'Video gönderiliyor…'**
  String get spinStarting;

  /// No description provided for @homeSpinVideo.
  ///
  /// In tr, this message translates to:
  /// **'360° Dönüş'**
  String get homeSpinVideo;

  /// No description provided for @homeSpinSelected.
  ///
  /// In tr, this message translates to:
  /// **'360° dönüş videosu'**
  String get homeSpinSelected;

  /// No description provided for @homeGarmentBack.
  ///
  /// In tr, this message translates to:
  /// **'Arka görsel (isteğe bağlı)'**
  String get homeGarmentBack;

  /// No description provided for @homeSpinPreset.
  ///
  /// In tr, this message translates to:
  /// **'Hazır 360° set'**
  String get homeSpinPreset;

  /// No description provided for @homeSpinOnModelFemale.
  ///
  /// In tr, this message translates to:
  /// **'Modelde gör · Kadın'**
  String get homeSpinOnModelFemale;

  /// No description provided for @homeSpinOnModelMale.
  ///
  /// In tr, this message translates to:
  /// **'Modelde gör · Erkek'**
  String get homeSpinOnModelMale;

  /// No description provided for @homeSpinAddVideo.
  ///
  /// In tr, this message translates to:
  /// **'Video ekle'**
  String get homeSpinAddVideo;

  /// No description provided for @homeSpinMannequinHint.
  ///
  /// In tr, this message translates to:
  /// **'Video gerekmez: seçtiğin kıyafet dönen mankene giydirilir'**
  String get homeSpinMannequinHint;

  /// No description provided for @homeSpinMannequinFemale.
  ///
  /// In tr, this message translates to:
  /// **'360° kadın manken'**
  String get homeSpinMannequinFemale;

  /// No description provided for @homeSpinMannequinMale.
  ///
  /// In tr, this message translates to:
  /// **'360° erkek manken'**
  String get homeSpinMannequinMale;

  /// No description provided for @homeSpinHint.
  ///
  /// In tr, this message translates to:
  /// **'Ayakların sabit, yavaşça tam tur dön (10–20 sn)'**
  String get homeSpinHint;

  /// No description provided for @homeSpinTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Video en fazla 60 MB olabilir; daha kısa bir video seçin.'**
  String get homeSpinTooLarge;

  /// No description provided for @spinUnknownError.
  ///
  /// In tr, this message translates to:
  /// **'beklenmeyen bir hata oluştu'**
  String get spinUnknownError;

  /// No description provided for @liveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Canlı Dene'**
  String get liveTitle;

  /// No description provided for @liveHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir kıyafet seç, birkaç saniyede üzerinde gör'**
  String get liveHint;

  /// No description provided for @liveUpdating.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleniyor…'**
  String get liveUpdating;

  /// No description provided for @liveSave.
  ///
  /// In tr, this message translates to:
  /// **'Tam kaliteyle kaydet'**
  String get liveSave;

  /// No description provided for @liveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı sorunu: {reason}'**
  String liveFailed(String reason);

  /// No description provided for @homeLive.
  ///
  /// In tr, this message translates to:
  /// **'Canlı dene'**
  String get homeLive;

  /// No description provided for @garmentShirt.
  ///
  /// In tr, this message translates to:
  /// **'Kareli Gömlek'**
  String get garmentShirt;

  /// No description provided for @garmentHoodie.
  ///
  /// In tr, this message translates to:
  /// **'Kapüşonlu Sweatshirt'**
  String get garmentHoodie;

  /// No description provided for @garmentSweater.
  ///
  /// In tr, this message translates to:
  /// **'Desenli Kazak'**
  String get garmentSweater;

  /// No description provided for @garmentTurtleneck.
  ///
  /// In tr, this message translates to:
  /// **'Balıkçı Yaka Kazak'**
  String get garmentTurtleneck;

  /// No description provided for @consentOverline.
  ///
  /// In tr, this message translates to:
  /// **'KVKK · AYDINLATMA METNİ'**
  String get consentOverline;

  /// No description provided for @consentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafların nasıl işlenir?'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In tr, this message translates to:
  /// **'SeeItOn, kıyafeti üzerinde gösterebilmek için yüklediğin fotoğrafları işler. 6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK) kapsamında seni bilgilendiriyor ve açık rızanı istiyoruz.'**
  String get consentIntro;

  /// No description provided for @consentDataTitle.
  ///
  /// In tr, this message translates to:
  /// **'HANGİ VERİLER'**
  String get consentDataTitle;

  /// No description provided for @consentDataBody.
  ///
  /// In tr, this message translates to:
  /// **'Hesap için e-posta adresin; deneme için yüklediğin kişi ve kıyafet fotoğrafları (yüzün ve vücudun görünebilir); gardıroba kaydetmeyi seçtiğin sonuç görselleri.'**
  String get consentDataBody;

  /// No description provided for @consentPurposeTitle.
  ///
  /// In tr, this message translates to:
  /// **'NE AMAÇLA'**
  String get consentPurposeTitle;

  /// No description provided for @consentPurposeBody.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca istediğin sanal deneme sonucunu üretmek ve kaydetmeyi seçtiğin sonuçları sana göstermek için. Fotoğrafların kimlik tespiti, reklam veya model eğitimi için kullanılmaz ve üçüncü kişilerle paylaşılmaz.'**
  String get consentPurposeBody;

  /// No description provided for @consentStorageTitle.
  ///
  /// In tr, this message translates to:
  /// **'NEREDE VE NE KADAR SÜRE'**
  String get consentStorageTitle;

  /// No description provided for @consentStorageBody.
  ///
  /// In tr, this message translates to:
  /// **'Deneme fotoğrafları yapay zeka sunucusunun belleğinde işlenir, diske yazılmaz ve yanıt gönderilince silinir. Kaydettiğin sonuçlar yalnızca senin erişebildiğin özel bir klasörde, sen silene kadar saklanır.'**
  String get consentStorageBody;

  /// No description provided for @consentRightsTitle.
  ///
  /// In tr, this message translates to:
  /// **'HAKLARIN'**
  String get consentRightsTitle;

  /// No description provided for @consentRightsBody.
  ///
  /// In tr, this message translates to:
  /// **'KVKK md. 11 uyarınca verilerinin işlenip işlenmediğini öğrenme, düzeltilmesini veya silinmesini isteme haklarına sahipsin. Kayıtlarını tek tek silebilir, Ayarlar\'dan hesabını ve tüm verilerini kalıcı olarak silebilir ya da bu rızayı geri çekebilirsin.'**
  String get consentRightsBody;

  /// No description provided for @consentCheckbox.
  ///
  /// In tr, this message translates to:
  /// **'Aydınlatma metnini okudum; fotoğraflarımın sanal deneme amacıyla işlenmesine açık rıza veriyorum.'**
  String get consentCheckbox;

  /// No description provided for @consentAccept.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve devam et'**
  String get consentAccept;

  /// No description provided for @consentWithdraw.
  ///
  /// In tr, this message translates to:
  /// **'Rızamı geri çek'**
  String get consentWithdraw;

  /// No description provided for @consentWithdrawn.
  ///
  /// In tr, this message translates to:
  /// **'Rızan geri çekildi. Fotoğraf yüklemek için metni yeniden onaylaman gerekir.'**
  String get consentWithdrawn;

  /// No description provided for @settingsPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'GİZLİLİK'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyNotice.
  ///
  /// In tr, this message translates to:
  /// **'KVKK aydınlatma metni'**
  String get settingsPrivacyNotice;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı ve verilerimi sil'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteHint.
  ///
  /// In tr, this message translates to:
  /// **'Gardıroptaki tüm görseller, kayıtlar ve hesabın kalıcı olarak silinir.'**
  String get settingsDeleteHint;

  /// No description provided for @settingsDeleteConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap silinsin mi?'**
  String get settingsDeleteConfirmTitle;

  /// No description provided for @settingsDeleteConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğin tüm sonuçlar ve hesabın kalıcı olarak silinecek. Bu işlem geri alınamaz.'**
  String get settingsDeleteConfirmBody;

  /// No description provided for @settingsDeleteConfirmYes.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı olarak sil'**
  String get settingsDeleteConfirmYes;

  /// No description provided for @settingsDeleteCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get settingsDeleteCancel;

  /// No description provided for @settingsDeleteDone.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ve tüm verilerin silindi.'**
  String get settingsDeleteDone;

  /// No description provided for @settingsDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hesap silinemedi. Bağlantını kontrol edip tekrar dene.'**
  String get settingsDeleteFailed;

  /// No description provided for @photoCheckTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğrafla sonuç iyi olmayabilir'**
  String get photoCheckTitle;

  /// No description provided for @photoCheckHint.
  ///
  /// In tr, this message translates to:
  /// **'En iyi sonuç için: tek kişi, önden, ayakta, sade arka plan ve vücuda oturan kıyafet.'**
  String get photoCheckHint;

  /// No description provided for @photoCheckContinue.
  ///
  /// In tr, this message translates to:
  /// **'Yine de dene'**
  String get photoCheckContinue;

  /// No description provided for @photoCheckChange.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get photoCheckChange;

  /// No description provided for @photoWarnNoPerson.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafta kişi bulunamadı.'**
  String get photoWarnNoPerson;

  /// No description provided for @photoWarnMultiple.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafta birden fazla kişi var; yalnızca bir kişi olmalı.'**
  String get photoWarnMultiple;

  /// No description provided for @photoWarnBack.
  ///
  /// In tr, this message translates to:
  /// **'Yüz görünmüyor; önden çekilmiş bir fotoğraf kullan.'**
  String get photoWarnBack;

  /// No description provided for @photoWarnSmall.
  ///
  /// In tr, this message translates to:
  /// **'Kişi kadrajda çok küçük; daha yakından, boydan çek.'**
  String get photoWarnSmall;

  /// No description provided for @photoWarnRegion.
  ///
  /// In tr, this message translates to:
  /// **'Denenecek bölge (üst ya da alt beden) fotoğrafta tam görünmüyor.'**
  String get photoWarnRegion;

  /// No description provided for @photoWarnLowRes.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafın çözünürlüğü düşük; daha net bir fotoğraf kullan.'**
  String get photoWarnLowRes;

  /// No description provided for @loadingErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Deneme tamamlanamadı'**
  String get loadingErrorTitle;

  /// No description provided for @actionRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get actionRetry;

  /// No description provided for @actionGoBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get actionGoBack;

  /// No description provided for @loadingDemoHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu manken ve kıyafet için önceden üretilmiş bir sonuç var; sunucu olmadan gösterilebilir.'**
  String get loadingDemoHint;

  /// No description provided for @loadingShowDemo.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonucu göster'**
  String get loadingShowDemo;

  /// No description provided for @resultDemoBadge.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonuç: sunucu kapalıyken önceden üretilmiş sonuç gösteriliyor.'**
  String get resultDemoBadge;

  /// No description provided for @settingsServer.
  ///
  /// In tr, this message translates to:
  /// **'SUNUCU'**
  String get settingsServer;

  /// No description provided for @settingsServerHint.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zeka sunucusunun adresi. Telefon ve bilgisayar aynı ağdayken bilgisayarın IP adresini yaz, örneğin 172.20.10.2:8000.'**
  String get settingsServerHint;

  /// No description provided for @settingsServerSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve bağlantıyı dene'**
  String get settingsServerSave;

  /// No description provided for @settingsServerOk.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuya bağlanıldı.'**
  String get settingsServerOk;

  /// No description provided for @settingsServerFail.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuya ulaşılamadı. Adresi ve iki cihazın aynı ağda olduğunu kontrol et.'**
  String get settingsServerFail;

  /// No description provided for @settingsServerInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir adres yaz, örneğin 172.20.10.2:8000.'**
  String get settingsServerInvalid;

  /// No description provided for @homeMyGarments.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerim'**
  String get homeMyGarments;

  /// No description provided for @myGarmentsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerim · {category}'**
  String myGarmentsTitle(String category);

  /// No description provided for @myGarmentsHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kıyafet fotoğrafların; dokununca denemeye eklenir.'**
  String get myGarmentsHint;

  /// No description provided for @myGarmentsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategoride kayıtlı kıyafetin yok. Galeriden ya da kameradan bir kıyafet seçince \"Kaydet\"e dokun, burada görünür.'**
  String get myGarmentsEmpty;

  /// No description provided for @myGarmentsNeedLogin.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerini kaydetmek ve burada görmek için giriş yap.'**
  String get myGarmentsNeedLogin;

  /// No description provided for @myGarmentsNotSetUp.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerim henüz kurulmadı (supabase/setup_garments.sql çalıştırılmalı).'**
  String get myGarmentsNotSetUp;

  /// No description provided for @myGarmentsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerin yüklenemedi. Bağlantını kontrol edip tekrar dene.'**
  String get myGarmentsLoadFailed;

  /// No description provided for @myGarmentsDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get myGarmentsDelete;

  /// No description provided for @myGarmentsDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet silinsin mi?'**
  String get myGarmentsDeleteTitle;

  /// No description provided for @myGarmentsDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf Kıyafetlerim listesinden ve hesabından kalıcı olarak silinir.'**
  String get myGarmentsDeleteBody;

  /// No description provided for @myGarmentsDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet silinemedi. Tekrar dene.'**
  String get myGarmentsDeleteFailed;

  /// No description provided for @myGarmentsSavePrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bu kıyafeti Kıyafetlerim\'e kaydetmek ister misin?'**
  String get myGarmentsSavePrompt;

  /// No description provided for @myGarmentsSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get myGarmentsSave;

  /// No description provided for @myGarmentsSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetlerim\'e kaydedildi.'**
  String get myGarmentsSaved;

  /// No description provided for @myGarmentsSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet kaydedilemedi. Bağlantını kontrol edip tekrar dene.'**
  String get myGarmentsSaveFailed;

  /// No description provided for @homeRackMine.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetim'**
  String get homeRackMine;

  /// No description provided for @homeRackAdd.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet ekle'**
  String get homeRackAdd;

  /// No description provided for @homeRackAddHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kıyafetinin fotoğrafını rafa ekle, istediğin zaman dene.'**
  String get homeRackAddHint;

  /// No description provided for @homeRackAddButton.
  ///
  /// In tr, this message translates to:
  /// **'KIYAFET EKLE'**
  String get homeRackAddButton;

  /// No description provided for @homeRackAdded.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafetin rafa eklendi ve seçildi.'**
  String get homeRackAdded;

  /// No description provided for @homeRackAskCategory.
  ///
  /// In tr, this message translates to:
  /// **'Bu kıyafet hangisi?'**
  String get homeRackAskCategory;

  /// No description provided for @homeRackDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet raftan ve hesabından silindi.'**
  String get homeRackDeleted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
