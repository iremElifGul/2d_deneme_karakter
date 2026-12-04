import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dikiş Payı'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Atölye 13\'ün Sırları'**
  String get appSubtitle;

  /// No description provided for @creatorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Karakterini Yarat'**
  String get creatorTitle;

  /// No description provided for @creatorNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Karakterinin adı...'**
  String get creatorNameHint;

  /// No description provided for @creatorReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get creatorReady;

  /// No description provided for @creatorRandom.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele'**
  String get creatorRandom;

  /// No description provided for @creatorUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri Al'**
  String get creatorUndo;

  /// No description provided for @creatorRedo.
  ///
  /// In tr, this message translates to:
  /// **'İleri Al'**
  String get creatorRedo;

  /// No description provided for @creatorRemove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get creatorRemove;

  /// No description provided for @creatorCustomColor.
  ///
  /// In tr, this message translates to:
  /// **'Serbest Renk'**
  String get creatorCustomColor;

  /// No description provided for @catSkin.
  ///
  /// In tr, this message translates to:
  /// **'Ten'**
  String get catSkin;

  /// No description provided for @catFace.
  ///
  /// In tr, this message translates to:
  /// **'Yüz'**
  String get catFace;

  /// No description provided for @catEyes.
  ///
  /// In tr, this message translates to:
  /// **'Gözler'**
  String get catEyes;

  /// No description provided for @catEyebrows.
  ///
  /// In tr, this message translates to:
  /// **'Kaşlar'**
  String get catEyebrows;

  /// No description provided for @catNose.
  ///
  /// In tr, this message translates to:
  /// **'Burun'**
  String get catNose;

  /// No description provided for @catLips.
  ///
  /// In tr, this message translates to:
  /// **'Dudak'**
  String get catLips;

  /// No description provided for @catHair.
  ///
  /// In tr, this message translates to:
  /// **'Saç'**
  String get catHair;

  /// No description provided for @catMakeup.
  ///
  /// In tr, this message translates to:
  /// **'Makyaj'**
  String get catMakeup;

  /// No description provided for @catOutfit.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet'**
  String get catOutfit;

  /// No description provided for @menuContinue.
  ///
  /// In tr, this message translates to:
  /// **'Hikayeye Devam Et'**
  String get menuContinue;

  /// No description provided for @menuAtelier.
  ///
  /// In tr, this message translates to:
  /// **'Atölye 13'**
  String get menuAtelier;

  /// No description provided for @menuEpisodes.
  ///
  /// In tr, this message translates to:
  /// **'Bölümler'**
  String get menuEpisodes;

  /// No description provided for @menuWardrobe.
  ///
  /// In tr, this message translates to:
  /// **'Gardırop'**
  String get menuWardrobe;

  /// No description provided for @menuRelationships.
  ///
  /// In tr, this message translates to:
  /// **'İlişkiler'**
  String get menuRelationships;

  /// No description provided for @menuEditCharacter.
  ///
  /// In tr, this message translates to:
  /// **'Karakteri Düzenle'**
  String get menuEditCharacter;

  /// No description provided for @atelierTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atölye 13'**
  String get atelierTitle;

  /// No description provided for @atelierShowcase.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri Vitrini'**
  String get atelierShowcase;

  /// No description provided for @atelierClues.
  ///
  /// In tr, this message translates to:
  /// **'İpucu Panosu'**
  String get atelierClues;

  /// No description provided for @atelierUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Açılan Kumaş ve Parçalar'**
  String get atelierUnlocked;

  /// No description provided for @atelierNoClues.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir ipucu toplamadın. Bölümleri oynayarak büyükannenin sırrını çöz.'**
  String get atelierNoClues;

  /// No description provided for @atelierNoClients.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tamamlanan müşteri hikayesi yok.'**
  String get atelierNoClients;

  /// No description provided for @wardrobeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gardırop'**
  String get wardrobeTitle;

  /// No description provided for @wardrobeSave.
  ///
  /// In tr, this message translates to:
  /// **'Görünümü Kaydet'**
  String get wardrobeSave;

  /// No description provided for @wardrobeSaved.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm kaydedildi!'**
  String get wardrobeSaved;

  /// No description provided for @episodesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bölümler'**
  String get episodesTitle;

  /// No description provided for @episodesPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oyna'**
  String get episodesPlay;

  /// No description provided for @episodesReplay.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Oyna'**
  String get episodesReplay;

  /// No description provided for @episodesKeyCost.
  ///
  /// In tr, this message translates to:
  /// **'1 Anahtar'**
  String get episodesKeyCost;

  /// No description provided for @relationshipsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlişkiler'**
  String get relationshipsTitle;

  /// No description provided for @stylingConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Tasarımı Onayla'**
  String get stylingConfirm;

  /// No description provided for @stylingScoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stil Uyumu'**
  String get stylingScoreTitle;

  /// No description provided for @traitBrave.
  ///
  /// In tr, this message translates to:
  /// **'Cesur'**
  String get traitBrave;

  /// No description provided for @traitElegant.
  ///
  /// In tr, this message translates to:
  /// **'Zarif'**
  String get traitElegant;

  /// No description provided for @traitRebel.
  ///
  /// In tr, this message translates to:
  /// **'Asi'**
  String get traitRebel;

  /// No description provided for @reputation.
  ///
  /// In tr, this message translates to:
  /// **'İtibar'**
  String get reputation;

  /// No description provided for @gems.
  ///
  /// In tr, this message translates to:
  /// **'Elmas'**
  String get gems;

  /// No description provided for @keys.
  ///
  /// In tr, this message translates to:
  /// **'Anahtar'**
  String get keys;

  /// No description provided for @fabrics.
  ///
  /// In tr, this message translates to:
  /// **'Kumaş'**
  String get fabrics;

  /// No description provided for @lockedRequirement.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get lockedRequirement;

  /// No description provided for @tapToContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için dokun'**
  String get tapToContinue;

  /// No description provided for @chapterComplete.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm Tamamlandı'**
  String get chapterComplete;

  /// No description provided for @returnToAtelier.
  ///
  /// In tr, this message translates to:
  /// **'Atölyeye Dön'**
  String get returnToAtelier;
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
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
