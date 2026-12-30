// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Exit Lines';

  @override
  String get play => 'Play';

  @override
  String level(int number) {
    return 'Level $number';
  }

  @override
  String linesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines left', one: '1 line left');
    return '$_temp0';
  }

  @override
  String get challenge => 'Challenge';

  @override
  String get withHole => 'with a hole';

  @override
  String get cleared => 'Cleared!';

  @override
  String get nextLevel => 'Next level';

  @override
  String get done => 'Done';

  @override
  String get perfectRun => 'Perfect run, no wrong taps.';

  @override
  String wrongTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count wrong taps', one: '1 wrong tap');
    return '$_temp0. Go for a perfect run next time.';
  }

  @override
  String get outOfDrops => 'Out of drops';

  @override
  String get blockedTip => 'That line was blocked. Hold a line to check its path before tapping.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get newLayout => 'New layout';

  @override
  String get easierNote => 'The new layout will be a little easier.';

  @override
  String get continueWithAd => 'Watch an ad: +1 drop';

  @override
  String get noMovesTitle => 'No moves left';

  @override
  String get noMovesBody => 'No line can get out. Shuffle for a fresh layout, free.';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get hint => 'Hint';

  @override
  String get pathGuides => 'Path guides';

  @override
  String get restart => 'Restart';

  @override
  String get back => 'Back';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Colours';

  @override
  String get language => 'Language';

  @override
  String get sound => 'Sound';

  @override
  String get vibration => 'Vibration';

  @override
  String get pathGuidesInfo => 'Show a faint line out of every arrowhead';

  @override
  String get reminders => 'Daily reminder';

  @override
  String get remindersInfo => 'A gentle reminder at 7 pm';

  @override
  String get reminderTitle => 'Your daily puzzle is ready';

  @override
  String get reminderBody => 'Keep your streak going 🔥';

  @override
  String get howToPlay => 'How to play';

  @override
  String time(String time) {
    return 'Time $time';
  }

  @override
  String get newSticker => 'New sticker for your album!';

  @override
  String eventComplete(int coins, int bricks) {
    return 'Event complete! +$coins coins, +$bricks bricks';
  }

  @override
  String beatTime(String time) {
    return 'Beat your friend\'s time: $time';
  }

  @override
  String get youWon => 'You beat your friend!';

  @override
  String get friendWon => 'Your friend was faster this time.';

  @override
  String get challengeFriend => 'Challenge a friend';

  @override
  String shareMessage(String name, String time, String code) {
    return 'Can you solve my Exit Lines puzzle \"$name\"? I did it in $time.\nOpen Exit Lines → Create → Code and paste:\n$code';
  }

  @override
  String shareMessageNoTime(String name, String code) {
    return 'Try my Exit Lines puzzle \"$name\"!\nOpen Exit Lines → Create → Code and paste:\n$code';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navLevels => 'Levels';

  @override
  String get navCreate => 'Create';

  @override
  String get navVillage => 'Gaam';

  @override
  String get navAlbum => 'Album';

  @override
  String get dailyPuzzle => 'Today\'s puzzle';

  @override
  String dailySolved(String time) {
    return 'Solved in $time';
  }

  @override
  String streak(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count day streak', one: '1 day streak');
    return '$_temp0';
  }

  @override
  String get dailyGift => 'Daily gift';

  @override
  String giftDay(int day) {
    return 'Day $day';
  }

  @override
  String get claim => 'Claim';

  @override
  String gotReward(String reward) {
    return 'You got $reward';
  }

  @override
  String event(String name) {
    return '$name event';
  }

  @override
  String eventProgress(int done, int total) {
    return '$done of $total solved';
  }

  @override
  String get eventFinished => 'All done. Well played!';

  @override
  String get tierEasy => 'Easy';

  @override
  String get tierMedium => 'Medium';

  @override
  String get tierHard => 'Hard';

  @override
  String get tierExpert => 'Expert';

  @override
  String tierRange(String tier, int from, int to) {
    return '$tier · $from–$to';
  }

  @override
  String get introTitle1 => 'Tap a line';

  @override
  String get introBody1 => 'Each line slides out the way its arrow points.';

  @override
  String get introTitle2 => 'Mind the way out';

  @override
  String get introBody2 => 'If another line is in the way, you lose a water drop. Hold a line to see its path first.';

  @override
  String get introTitle3 => 'Reveal the picture';

  @override
  String get introBody3 => 'Free every line to reveal the picture and keep it as a sticker.';

  @override
  String get next => 'Next';

  @override
  String get startPlaying => 'Start playing';

  @override
  String get createTitle => 'Create a puzzle';

  @override
  String get sourceType => 'Type';

  @override
  String get sourceDraw => 'Draw';

  @override
  String get sourcePhoto => 'Photo';

  @override
  String get sourceCode => 'Code';

  @override
  String get typeHint => 'A word, a name or a thing';

  @override
  String get fromLibrary => 'From the library';

  @override
  String get useLetters => 'Use the letters';

  @override
  String get drawHint => 'Draw a big, filled shape with your finger';

  @override
  String get clear => 'Clear';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get photoTip => 'Works best with one object on a plain background.';

  @override
  String get photoNoObject => 'No clear object found. Try a plainer background.';

  @override
  String get codeHint => 'Paste a puzzle code or message';

  @override
  String get codeInvalid => 'That code does not look right.';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get puzzleName => 'Name';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved to My puzzles';

  @override
  String get share => 'Share';

  @override
  String get delete => 'Delete';

  @override
  String get myPuzzles => 'My puzzles';

  @override
  String get noPuzzles => 'Puzzles you make or receive appear here.';

  @override
  String bestTime(String time) {
    return 'Best $time';
  }

  @override
  String get pickFirst => 'Choose a picture first.';

  @override
  String get villageIntro => 'Build with bricks from solved puzzles. Every building helps in later puzzles.';

  @override
  String get build => 'Build';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get topLevel => 'Top level';

  @override
  String unlocksAt(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String buildingLevel(int level, int max) {
    return 'Level $level of $max';
  }

  @override
  String get notEnoughBricks => 'Not enough bricks yet. Solve puzzles to earn more.';

  @override
  String get wellName => 'Well';

  @override
  String get wellInfo => '+1 water drop in every puzzle, per level';

  @override
  String get templeName => 'Temple';

  @override
  String get templeInfo => 'Your daily streak survives one missed day';

  @override
  String get workshopName => 'Workshop';

  @override
  String get workshopInfo => '+1 free hint in the daily gift, per level';

  @override
  String get lighthouseName => 'Lighthouse';

  @override
  String get lighthouseInfo => '+1 free hint in every puzzle, per level';

  @override
  String get clockTowerName => 'Clock tower';

  @override
  String get clockTowerInfo => 'One blocked tap per puzzle costs no drop, per level';

  @override
  String get banyanName => 'Banyan tree';

  @override
  String get banyanInfo => '+20% coins from puzzles, per level';

  @override
  String albumCount(int count, int total) {
    return '$count of $total stickers';
  }

  @override
  String get shop => 'Shop';

  @override
  String get coins => 'Coins';

  @override
  String get hints => 'Hints';

  @override
  String get bricks => 'Bricks';

  @override
  String get noHintsLeft => 'No hints left';

  @override
  String get freeHint => 'Free hint';

  @override
  String get watchAdForHint => 'Watch an ad: +1 hint';

  @override
  String get adNotReady => 'No ad is ready right now. Try again in a moment.';

  @override
  String buyHintWithCoins(int price) {
    return 'Buy 1 hint for $price coins';
  }

  @override
  String get notEnoughCoins => 'Not enough coins yet.';

  @override
  String get hintPacks => 'Hint packs';

  @override
  String hintCount(int count) {
    return '$count hints';
  }

  @override
  String pricePerHint(String price) {
    return '$price per hint';
  }

  @override
  String get bestValue => 'Best value';

  @override
  String get starterPack => 'Starter pack';

  @override
  String get starterInfo => '10 hints and 500 coins, once only';

  @override
  String get passName => 'Gaam Pass';

  @override
  String get passInfo => '2 extra hints every day and double bricks';

  @override
  String get passActive => 'Active';

  @override
  String get storeUnavailable => 'The shop cannot be reached right now. Check your internet and try again.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get owned => 'Owned';

  @override
  String get coachTap => 'Tap the glowing line. It slides out the way its arrow points.';

  @override
  String get coachHold => 'Not sure? Hold a line to see its path: green is clear, red is blocked.';

  @override
  String get coachFinish => 'Now free every line to reveal the picture!';

  @override
  String get coachBlocked => 'Blocked! Another line was in the way, so you lost a drop. Hold a line to check its path.';

  @override
  String get restartTitle => 'Start again?';

  @override
  String get restartBody => 'Your moves on this board will be lost.';

  @override
  String get cancel => 'Cancel';

  @override
  String get buildFailedTitle => 'Something went wrong';

  @override
  String get buildFailedBody => 'This puzzle could not be made. Please try another one.';

  @override
  String get zoom => 'Zoom';

  @override
  String pricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String get passTerms => 'Renews every month until you cancel it in your store account.';

  @override
  String get purchaseDone => 'Thank you! Your purchase is ready.';

  @override
  String get purchasePending => 'Your payment is being processed. You get your purchase as soon as it is done.';

  @override
  String get purchaseFailed => 'The purchase did not go through. Please try again.';

  @override
  String get notificationsBlocked => 'Notifications are off for this app. Turn them on in your phone\'s settings.';

  @override
  String get photoFailed => 'That photo could not be opened.';

  @override
  String get tipIce => 'New: ice lines! Tap once to crack the ice, and again to send the line out.';

  @override
  String get tipLocks =>
      'New: locked lines! Free the key line first, then the line with the lock of the same colour opens.';

  @override
  String shareLevel(int number, String name, String time) {
    return 'I solved level $number ($name) in Exit Lines in $time! Can you do it faster?';
  }

  @override
  String get calendar => 'Daily calendar';

  @override
  String get calendarInfo => 'Play any day you missed. Only today\'s puzzle counts for your streak.';

  @override
  String monthProgress(int done, int total) {
    return '$done of $total days solved';
  }

  @override
  String trophyInfo(int coins, int bricks) {
    return 'Solve every day of the month to win the trophy: +$coins coins, +$bricks bricks';
  }

  @override
  String get trophyWon => 'Trophy won! The whole month is solved.';

  @override
  String monthComplete(int coins, int bricks) {
    return 'Month complete! Trophy won: +$coins coins, +$bricks bricks';
  }
}
