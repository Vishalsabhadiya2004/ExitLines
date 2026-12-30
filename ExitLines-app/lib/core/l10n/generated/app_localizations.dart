import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('gu')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Lines'**
  String get appTitle;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String level(int number);

  /// No description provided for @linesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line left} other{{count} lines left}}'**
  String linesLeft(int count);

  /// No description provided for @challenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challenge;

  /// No description provided for @withHole.
  ///
  /// In en, this message translates to:
  /// **'with a hole'**
  String get withHole;

  /// No description provided for @cleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared!'**
  String get cleared;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @perfectRun.
  ///
  /// In en, this message translates to:
  /// **'Perfect run, no wrong taps.'**
  String get perfectRun;

  /// No description provided for @wrongTaps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wrong tap} other{{count} wrong taps}}. Go for a perfect run next time.'**
  String wrongTaps(int count);

  /// No description provided for @outOfDrops.
  ///
  /// In en, this message translates to:
  /// **'Out of drops'**
  String get outOfDrops;

  /// No description provided for @blockedTip.
  ///
  /// In en, this message translates to:
  /// **'That line was blocked. Hold a line to check its path before tapping.'**
  String get blockedTip;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @newLayout.
  ///
  /// In en, this message translates to:
  /// **'New layout'**
  String get newLayout;

  /// No description provided for @easierNote.
  ///
  /// In en, this message translates to:
  /// **'The new layout will be a little easier.'**
  String get easierNote;

  /// No description provided for @continueWithAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: +1 drop'**
  String get continueWithAd;

  /// No description provided for @noMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get noMovesTitle;

  /// No description provided for @noMovesBody.
  ///
  /// In en, this message translates to:
  /// **'No line can get out. Shuffle for a fresh layout, free.'**
  String get noMovesBody;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @pathGuides.
  ///
  /// In en, this message translates to:
  /// **'Path guides'**
  String get pathGuides;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @pathGuidesInfo.
  ///
  /// In en, this message translates to:
  /// **'Show a faint line out of every arrowhead'**
  String get pathGuidesInfo;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminders;

  /// No description provided for @remindersInfo.
  ///
  /// In en, this message translates to:
  /// **'A gentle reminder at 7 pm'**
  String get remindersInfo;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily puzzle is ready'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak going 🔥'**
  String get reminderBody;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time {time}'**
  String time(String time);

  /// No description provided for @newSticker.
  ///
  /// In en, this message translates to:
  /// **'New sticker for your album!'**
  String get newSticker;

  /// No description provided for @eventComplete.
  ///
  /// In en, this message translates to:
  /// **'Event complete! +{coins} coins, +{bricks} bricks'**
  String eventComplete(int coins, int bricks);

  /// No description provided for @beatTime.
  ///
  /// In en, this message translates to:
  /// **'Beat your friend\'s time: {time}'**
  String beatTime(String time);

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You beat your friend!'**
  String get youWon;

  /// No description provided for @friendWon.
  ///
  /// In en, this message translates to:
  /// **'Your friend was faster this time.'**
  String get friendWon;

  /// No description provided for @challengeFriend.
  ///
  /// In en, this message translates to:
  /// **'Challenge a friend'**
  String get challengeFriend;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'Can you solve my Exit Lines puzzle \"{name}\"? I did it in {time}.\nOpen Exit Lines → Create → Code and paste:\n{code}'**
  String shareMessage(String name, String time, String code);

  /// No description provided for @shareMessageNoTime.
  ///
  /// In en, this message translates to:
  /// **'Try my Exit Lines puzzle \"{name}\"!\nOpen Exit Lines → Create → Code and paste:\n{code}'**
  String shareMessageNoTime(String name, String code);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLevels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get navLevels;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navVillage.
  ///
  /// In en, this message translates to:
  /// **'Gaam'**
  String get navVillage;

  /// No description provided for @navAlbum.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get navAlbum;

  /// No description provided for @dailyPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s puzzle'**
  String get dailyPuzzle;

  /// No description provided for @dailySolved.
  ///
  /// In en, this message translates to:
  /// **'Solved in {time}'**
  String dailySolved(String time);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} day streak}}'**
  String streak(int count);

  /// No description provided for @dailyGift.
  ///
  /// In en, this message translates to:
  /// **'Daily gift'**
  String get dailyGift;

  /// No description provided for @giftDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String giftDay(int day);

  /// No description provided for @claim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claim;

  /// No description provided for @gotReward.
  ///
  /// In en, this message translates to:
  /// **'You got {reward}'**
  String gotReward(String reward);

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'{name} event'**
  String event(String name);

  /// No description provided for @eventProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} solved'**
  String eventProgress(int done, int total);

  /// No description provided for @eventFinished.
  ///
  /// In en, this message translates to:
  /// **'All done. Well played!'**
  String get eventFinished;

  /// No description provided for @tierEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get tierEasy;

  /// No description provided for @tierMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tierMedium;

  /// No description provided for @tierHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get tierHard;

  /// No description provided for @tierExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get tierExpert;

  /// No description provided for @tierRange.
  ///
  /// In en, this message translates to:
  /// **'{tier} · {from}–{to}'**
  String tierRange(String tier, int from, int to);

  /// No description provided for @introTitle1.
  ///
  /// In en, this message translates to:
  /// **'Tap a line'**
  String get introTitle1;

  /// No description provided for @introBody1.
  ///
  /// In en, this message translates to:
  /// **'Each line slides out the way its arrow points.'**
  String get introBody1;

  /// No description provided for @introTitle2.
  ///
  /// In en, this message translates to:
  /// **'Mind the way out'**
  String get introTitle2;

  /// No description provided for @introBody2.
  ///
  /// In en, this message translates to:
  /// **'If another line is in the way, you lose a water drop. Hold a line to see its path first.'**
  String get introBody2;

  /// No description provided for @introTitle3.
  ///
  /// In en, this message translates to:
  /// **'Reveal the picture'**
  String get introTitle3;

  /// No description provided for @introBody3.
  ///
  /// In en, this message translates to:
  /// **'Free every line to reveal the picture and keep it as a sticker.'**
  String get introBody3;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @startPlaying.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get startPlaying;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a puzzle'**
  String get createTitle;

  /// No description provided for @sourceType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sourceType;

  /// No description provided for @sourceDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get sourceDraw;

  /// No description provided for @sourcePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get sourcePhoto;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get sourceCode;

  /// No description provided for @typeHint.
  ///
  /// In en, this message translates to:
  /// **'A word, a name or a thing'**
  String get typeHint;

  /// No description provided for @fromLibrary.
  ///
  /// In en, this message translates to:
  /// **'From the library'**
  String get fromLibrary;

  /// No description provided for @useLetters.
  ///
  /// In en, this message translates to:
  /// **'Use the letters'**
  String get useLetters;

  /// No description provided for @drawHint.
  ///
  /// In en, this message translates to:
  /// **'Draw a big, filled shape with your finger'**
  String get drawHint;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @photoTip.
  ///
  /// In en, this message translates to:
  /// **'Works best with one object on a plain background.'**
  String get photoTip;

  /// No description provided for @photoNoObject.
  ///
  /// In en, this message translates to:
  /// **'No clear object found. Try a plainer background.'**
  String get photoNoObject;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a puzzle code or message'**
  String get codeHint;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code does not look right.'**
  String get codeInvalid;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get difficultyExpert;

  /// No description provided for @puzzleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get puzzleName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to My puzzles'**
  String get saved;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @myPuzzles.
  ///
  /// In en, this message translates to:
  /// **'My puzzles'**
  String get myPuzzles;

  /// No description provided for @noPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzles you make or receive appear here.'**
  String get noPuzzles;

  /// No description provided for @bestTime.
  ///
  /// In en, this message translates to:
  /// **'Best {time}'**
  String bestTime(String time);

  /// No description provided for @pickFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture first.'**
  String get pickFirst;

  /// No description provided for @villageIntro.
  ///
  /// In en, this message translates to:
  /// **'Build with bricks from solved puzzles. Every building helps in later puzzles.'**
  String get villageIntro;

  /// No description provided for @build.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get build;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @topLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get topLevel;

  /// No description provided for @unlocksAt.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String unlocksAt(int level);

  /// No description provided for @buildingLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of {max}'**
  String buildingLevel(int level, int max);

  /// No description provided for @notEnoughBricks.
  ///
  /// In en, this message translates to:
  /// **'Not enough bricks yet. Solve puzzles to earn more.'**
  String get notEnoughBricks;

  /// No description provided for @wellName.
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get wellName;

  /// No description provided for @wellInfo.
  ///
  /// In en, this message translates to:
  /// **'+1 water drop in every puzzle, per level'**
  String get wellInfo;

  /// No description provided for @templeName.
  ///
  /// In en, this message translates to:
  /// **'Temple'**
  String get templeName;

  /// No description provided for @templeInfo.
  ///
  /// In en, this message translates to:
  /// **'Your daily streak survives one missed day'**
  String get templeInfo;

  /// No description provided for @workshopName.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get workshopName;

  /// No description provided for @workshopInfo.
  ///
  /// In en, this message translates to:
  /// **'+1 free hint in the daily gift, per level'**
  String get workshopInfo;

  /// No description provided for @lighthouseName.
  ///
  /// In en, this message translates to:
  /// **'Lighthouse'**
  String get lighthouseName;

  /// No description provided for @lighthouseInfo.
  ///
  /// In en, this message translates to:
  /// **'+1 free hint in every puzzle, per level'**
  String get lighthouseInfo;

  /// No description provided for @clockTowerName.
  ///
  /// In en, this message translates to:
  /// **'Clock tower'**
  String get clockTowerName;

  /// No description provided for @clockTowerInfo.
  ///
  /// In en, this message translates to:
  /// **'One blocked tap per puzzle costs no drop, per level'**
  String get clockTowerInfo;

  /// No description provided for @banyanName.
  ///
  /// In en, this message translates to:
  /// **'Banyan tree'**
  String get banyanName;

  /// No description provided for @banyanInfo.
  ///
  /// In en, this message translates to:
  /// **'+20% coins from puzzles, per level'**
  String get banyanInfo;

  /// No description provided for @albumCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} stickers'**
  String albumCount(int count, int total);

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @hints.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get hints;

  /// No description provided for @bricks.
  ///
  /// In en, this message translates to:
  /// **'Bricks'**
  String get bricks;

  /// No description provided for @noHintsLeft.
  ///
  /// In en, this message translates to:
  /// **'No hints left'**
  String get noHintsLeft;

  /// No description provided for @freeHint.
  ///
  /// In en, this message translates to:
  /// **'Free hint'**
  String get freeHint;

  /// No description provided for @watchAdForHint.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: +1 hint'**
  String get watchAdForHint;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'No ad is ready right now. Try again in a moment.'**
  String get adNotReady;

  /// No description provided for @buyHintWithCoins.
  ///
  /// In en, this message translates to:
  /// **'Buy 1 hint for {price} coins'**
  String buyHintWithCoins(int price);

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins yet.'**
  String get notEnoughCoins;

  /// No description provided for @hintPacks.
  ///
  /// In en, this message translates to:
  /// **'Hint packs'**
  String get hintPacks;

  /// No description provided for @hintCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hints'**
  String hintCount(int count);

  /// No description provided for @pricePerHint.
  ///
  /// In en, this message translates to:
  /// **'{price} per hint'**
  String pricePerHint(String price);

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @starterPack.
  ///
  /// In en, this message translates to:
  /// **'Starter pack'**
  String get starterPack;

  /// No description provided for @starterInfo.
  ///
  /// In en, this message translates to:
  /// **'10 hints and 500 coins, once only'**
  String get starterInfo;

  /// No description provided for @passName.
  ///
  /// In en, this message translates to:
  /// **'Gaam Pass'**
  String get passName;

  /// No description provided for @passInfo.
  ///
  /// In en, this message translates to:
  /// **'2 extra hints every day and double bricks'**
  String get passInfo;

  /// No description provided for @passActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get passActive;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The shop cannot be reached right now. Check your internet and try again.'**
  String get storeUnavailable;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @owned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get owned;

  /// No description provided for @coachTap.
  ///
  /// In en, this message translates to:
  /// **'Tap the glowing line. It slides out the way its arrow points.'**
  String get coachTap;

  /// No description provided for @coachHold.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Hold a line to see its path: green is clear, red is blocked.'**
  String get coachHold;

  /// No description provided for @coachFinish.
  ///
  /// In en, this message translates to:
  /// **'Now free every line to reveal the picture!'**
  String get coachFinish;

  /// No description provided for @coachBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked! Another line was in the way, so you lost a drop. Hold a line to check its path.'**
  String get coachBlocked;

  /// No description provided for @restartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start again?'**
  String get restartTitle;

  /// No description provided for @restartBody.
  ///
  /// In en, this message translates to:
  /// **'Your moves on this board will be lost.'**
  String get restartBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @buildFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get buildFailedTitle;

  /// No description provided for @buildFailedBody.
  ///
  /// In en, this message translates to:
  /// **'This puzzle could not be made. Please try another one.'**
  String get buildFailedBody;

  /// No description provided for @zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoom;

  /// No description provided for @pricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String pricePerMonth(String price);

  /// No description provided for @passTerms.
  ///
  /// In en, this message translates to:
  /// **'Renews every month until you cancel it in your store account.'**
  String get passTerms;

  /// No description provided for @purchaseDone.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your purchase is ready.'**
  String get purchaseDone;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is being processed. You get your purchase as soon as it is done.'**
  String get purchasePending;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Please try again.'**
  String get purchaseFailed;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app. Turn them on in your phone\'s settings.'**
  String get notificationsBlocked;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be opened.'**
  String get photoFailed;

  /// No description provided for @tipIce.
  ///
  /// In en, this message translates to:
  /// **'New: ice lines! Tap once to crack the ice, and again to send the line out.'**
  String get tipIce;

  /// No description provided for @tipLocks.
  ///
  /// In en, this message translates to:
  /// **'New: locked lines! Free the key line first, then the line with the lock of the same colour opens.'**
  String get tipLocks;

  /// No description provided for @shareLevel.
  ///
  /// In en, this message translates to:
  /// **'I solved level {number} ({name}) in Exit Lines in {time}! Can you do it faster?'**
  String shareLevel(int number, String name, String time);

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Daily calendar'**
  String get calendar;

  /// No description provided for @calendarInfo.
  ///
  /// In en, this message translates to:
  /// **'Play any day you missed. Only today\'s puzzle counts for your streak.'**
  String get calendarInfo;

  /// No description provided for @monthProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} days solved'**
  String monthProgress(int done, int total);

  /// No description provided for @trophyInfo.
  ///
  /// In en, this message translates to:
  /// **'Solve every day of the month to win the trophy: +{coins} coins, +{bricks} bricks'**
  String trophyInfo(int coins, int bricks);

  /// No description provided for @trophyWon.
  ///
  /// In en, this message translates to:
  /// **'Trophy won! The whole month is solved.'**
  String get trophyWon;

  /// No description provided for @monthComplete.
  ///
  /// In en, this message translates to:
  /// **'Month complete! Trophy won: +{coins} coins, +{bricks} bricks'**
  String monthComplete(int coins, int bricks);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'gu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
