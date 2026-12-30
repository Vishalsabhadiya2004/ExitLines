// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'Exit Lines';

  @override
  String get play => 'રમો';

  @override
  String level(int number) {
    return 'સ્તર $number';
  }

  @override
  String linesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count રેખાઓ બાકી');
    return '$_temp0';
  }

  @override
  String get challenge => 'પડકાર';

  @override
  String get withHole => 'કાણાવાળો';

  @override
  String get cleared => 'શાબાશ!';

  @override
  String get nextLevel => 'આગળનું સ્તર';

  @override
  String get done => 'પૂર્ણ';

  @override
  String get perfectRun => 'સંપૂર્ણ રમત, એક પણ ભૂલ નહીં.';

  @override
  String wrongTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ખોટા ટૅપ');
    return '$_temp0. આગલી વખતે ભૂલ વગર પ્રયાસ કરો.';
  }

  @override
  String get outOfDrops => 'ટીપાં પૂરાં થયાં';

  @override
  String get blockedTip => 'એ રેખા અટકેલી હતી. ટૅપ કરતાં પહેલાં રેખાને દબાવી રાખીને તેનો રસ્તો જુઓ.';

  @override
  String get tryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get newLayout => 'નવી ગોઠવણ';

  @override
  String get easierNote => 'નવી ગોઠવણ થોડી સહેલી હશે.';

  @override
  String get continueWithAd => 'જાહેરાત જુઓ: +1 ટીપું';

  @override
  String get noMovesTitle => 'કોઈ ચાલ બાકી નથી';

  @override
  String get noMovesBody => 'કોઈ રેખા બહાર નીકળી શકતી નથી. નવી ગોઠવણ માટે શફલ કરો, મફત.';

  @override
  String get shuffle => 'શફલ';

  @override
  String get hint => 'સંકેત';

  @override
  String get pathGuides => 'રસ્તાની રેખાઓ';

  @override
  String get restart => 'ફરી શરૂ કરો';

  @override
  String get back => 'પાછળ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get theme => 'રંગો';

  @override
  String get language => 'ભાષા';

  @override
  String get sound => 'અવાજ';

  @override
  String get vibration => 'કંપન';

  @override
  String get pathGuidesInfo => 'દરેક તીરમાંથી બહાર જતી આછી રેખા બતાવો';

  @override
  String get reminders => 'રોજની યાદ';

  @override
  String get remindersInfo => 'સાંજે 7 વાગ્યે હળવી યાદ';

  @override
  String get reminderTitle => 'આજની પઝલ તૈયાર છે';

  @override
  String get reminderBody => 'તમારી સળંગ રમત ચાલુ રાખો 🔥';

  @override
  String get howToPlay => 'કેવી રીતે રમવું';

  @override
  String time(String time) {
    return 'સમય $time';
  }

  @override
  String get newSticker => 'તમારા આલ્બમ માટે નવું સ્ટિકર!';

  @override
  String eventComplete(int coins, int bricks) {
    return 'ઉત્સવ પૂર્ણ! +$coins સિક્કા, +$bricks ઈંટો';
  }

  @override
  String beatTime(String time) {
    return 'મિત્રનો સમય હરાવો: $time';
  }

  @override
  String get youWon => 'તમે મિત્રને હરાવ્યા!';

  @override
  String get friendWon => 'આ વખતે મિત્ર ઝડપી હતા.';

  @override
  String get challengeFriend => 'મિત્રને પડકાર આપો';

  @override
  String shareMessage(String name, String time, String code) {
    return 'શું તમે મારી Exit Lines પઝલ \"$name\" ઉકેલી શકો? મેં $time માં ઉકેલી.\nExit Lines ખોલો → બનાવો → કોડ અને પેસ્ટ કરો:\n$code';
  }

  @override
  String shareMessageNoTime(String name, String code) {
    return 'મારી Exit Lines પઝલ \"$name\" રમી જુઓ!\nExit Lines ખોલો → બનાવો → કોડ અને પેસ્ટ કરો:\n$code';
  }

  @override
  String get navHome => 'હોમ';

  @override
  String get navLevels => 'સ્તરો';

  @override
  String get navCreate => 'બનાવો';

  @override
  String get navVillage => 'ગામ';

  @override
  String get navAlbum => 'આલ્બમ';

  @override
  String get dailyPuzzle => 'આજની પઝલ';

  @override
  String dailySolved(String time) {
    return '$time માં ઉકેલી';
  }

  @override
  String streak(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count દિવસ સળંગ');
    return '$_temp0';
  }

  @override
  String get dailyGift => 'રોજની ભેટ';

  @override
  String giftDay(int day) {
    return 'દિવસ $day';
  }

  @override
  String get claim => 'લો';

  @override
  String gotReward(String reward) {
    return 'તમને મળ્યું $reward';
  }

  @override
  String event(String name) {
    return '$name ઉત્સવ';
  }

  @override
  String eventProgress(int done, int total) {
    return '$total માંથી $done ઉકેલી';
  }

  @override
  String get eventFinished => 'બધી પૂરી. ખૂબ સરસ!';

  @override
  String get tierEasy => 'સહેલું';

  @override
  String get tierMedium => 'મધ્યમ';

  @override
  String get tierHard => 'અઘરું';

  @override
  String get tierExpert => 'નિષ્ણાત';

  @override
  String tierRange(String tier, int from, int to) {
    return '$tier · $from–$to';
  }

  @override
  String get introTitle1 => 'રેખા પર ટૅપ કરો';

  @override
  String get introBody1 => 'દરેક રેખા તેના તીરની દિશામાં બહાર સરકે છે.';

  @override
  String get introTitle2 => 'રસ્તો ધ્યાનથી જુઓ';

  @override
  String get introBody2 => 'રસ્તામાં બીજી રેખા હોય તો એક ટીપું જાય. પહેલાં રેખા દબાવી રાખીને રસ્તો જુઓ.';

  @override
  String get introTitle3 => 'ચિત્ર ખોલો';

  @override
  String get introBody3 => 'બધી રેખાઓ બહાર કાઢો, ચિત્ર ખુલશે અને સ્ટિકર તરીકે સાચવાશે.';

  @override
  String get next => 'આગળ';

  @override
  String get startPlaying => 'રમવાનું શરૂ કરો';

  @override
  String get createTitle => 'પઝલ બનાવો';

  @override
  String get sourceType => 'લખો';

  @override
  String get sourceDraw => 'દોરો';

  @override
  String get sourcePhoto => 'ફોટો';

  @override
  String get sourceCode => 'કોડ';

  @override
  String get typeHint => 'કોઈ શબ્દ, નામ અથવા વસ્તુ';

  @override
  String get fromLibrary => 'સંગ્રહમાંથી';

  @override
  String get useLetters => 'અક્ષરો વાપરો';

  @override
  String get drawHint => 'આંગળીથી મોટો, ભરેલો આકાર દોરો';

  @override
  String get clear => 'ભૂંસો';

  @override
  String get choosePhoto => 'ફોટો પસંદ કરો';

  @override
  String get takePhoto => 'ફોટો પાડો';

  @override
  String get photoTip => 'સાદી પૃષ્ઠભૂમિ પર એક વસ્તુ હોય તો સૌથી સારું.';

  @override
  String get photoNoObject => 'સ્પષ્ટ વસ્તુ ન મળી. સાદી પૃષ્ઠભૂમિ અજમાવો.';

  @override
  String get codeHint => 'પઝલ કોડ અથવા સંદેશ પેસ્ટ કરો';

  @override
  String get codeInvalid => 'આ કોડ બરાબર નથી લાગતો.';

  @override
  String get difficulty => 'મુશ્કેલી';

  @override
  String get difficultyEasy => 'સહેલું';

  @override
  String get difficultyMedium => 'મધ્યમ';

  @override
  String get difficultyHard => 'અઘરું';

  @override
  String get difficultyExpert => 'નિષ્ણાત';

  @override
  String get puzzleName => 'નામ';

  @override
  String get save => 'સાચવો';

  @override
  String get saved => 'મારી પઝલમાં સાચવ્યું';

  @override
  String get share => 'શેર કરો';

  @override
  String get delete => 'કાઢી નાખો';

  @override
  String get myPuzzles => 'મારી પઝલ';

  @override
  String get noPuzzles => 'તમે બનાવેલી કે મેળવેલી પઝલ અહીં દેખાશે.';

  @override
  String bestTime(String time) {
    return 'શ્રેષ્ઠ $time';
  }

  @override
  String get pickFirst => 'પહેલાં ચિત્ર પસંદ કરો.';

  @override
  String get villageIntro => 'ઉકેલેલી પઝલની ઈંટોથી બાંધકામ કરો. દરેક ઇમારત આગળની પઝલમાં મદદ કરે છે.';

  @override
  String get build => 'બાંધો';

  @override
  String get upgrade => 'સુધારો';

  @override
  String get topLevel => 'સૌથી ઊંચું સ્તર';

  @override
  String unlocksAt(int level) {
    return 'સ્તર $level પર ખૂલશે';
  }

  @override
  String buildingLevel(int level, int max) {
    return '$max માંથી સ્તર $level';
  }

  @override
  String get notEnoughBricks => 'હજુ પૂરતી ઈંટો નથી. વધુ મેળવવા પઝલ ઉકેલો.';

  @override
  String get wellName => 'કૂવો';

  @override
  String get wellInfo => 'દરેક સ્તરે, દરેક પઝલમાં +1 ટીપું';

  @override
  String get templeName => 'મંદિર';

  @override
  String get templeInfo => 'એક દિવસ ચૂકો તો પણ સળંગ રમત ચાલુ રહે';

  @override
  String get workshopName => 'કારખાનું';

  @override
  String get workshopInfo => 'દરેક સ્તરે, રોજની ભેટમાં +1 મફત સંકેત';

  @override
  String get lighthouseName => 'દીવાદાંડી';

  @override
  String get lighthouseInfo => 'દરેક સ્તરે, દરેક પઝલમાં +1 મફત સંકેત';

  @override
  String get clockTowerName => 'ઘડિયાળ ટાવર';

  @override
  String get clockTowerInfo => 'દરેક સ્તરે, દરેક પઝલમાં એક અટકેલો ટૅપ ટીપું નહીં લે';

  @override
  String get banyanName => 'વડલો';

  @override
  String get banyanInfo => 'દરેક સ્તરે, પઝલમાંથી +20% સિક્કા';

  @override
  String albumCount(int count, int total) {
    return '$total માંથી $count સ્ટિકર';
  }

  @override
  String get shop => 'દુકાન';

  @override
  String get coins => 'સિક્કા';

  @override
  String get hints => 'સંકેત';

  @override
  String get bricks => 'ઈંટો';

  @override
  String get noHintsLeft => 'કોઈ સંકેત બાકી નથી';

  @override
  String get freeHint => 'મફત સંકેત';

  @override
  String get watchAdForHint => 'જાહેરાત જુઓ: +1 સંકેત';

  @override
  String get adNotReady => 'અત્યારે કોઈ જાહેરાત તૈયાર નથી. થોડી વારમાં ફરી પ્રયાસ કરો.';

  @override
  String buyHintWithCoins(int price) {
    return '$price સિક્કામાં 1 સંકેત લો';
  }

  @override
  String get notEnoughCoins => 'હજુ પૂરતા સિક્કા નથી.';

  @override
  String get hintPacks => 'સંકેત પૅક';

  @override
  String hintCount(int count) {
    return '$count સંકેત';
  }

  @override
  String pricePerHint(String price) {
    return 'એક સંકેતના $price';
  }

  @override
  String get bestValue => 'સૌથી સસ્તું';

  @override
  String get starterPack => 'શરૂઆતનું પૅક';

  @override
  String get starterInfo => '10 સંકેત અને 500 સિક્કા, માત્ર એક વાર';

  @override
  String get passName => 'ગામ પાસ';

  @override
  String get passInfo => 'રોજ 2 વધારાના સંકેત અને બમણી ઈંટો';

  @override
  String get passActive => 'ચાલુ';

  @override
  String get storeUnavailable => 'અત્યારે દુકાન ખૂલી શકતી નથી. ઇન્ટરનેટ તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get restorePurchases => 'ખરીદી પાછી મેળવો';

  @override
  String get owned => 'તમારું';

  @override
  String get coachTap => 'ઝબકતી રેખા પર ટૅપ કરો. તે તીરની દિશામાં બહાર સરકશે.';

  @override
  String get coachHold => 'ખાતરી નથી? રેખા દબાવી રાખો: લીલો રસ્તો ખુલ્લો, લાલ રસ્તો બંધ.';

  @override
  String get coachFinish => 'હવે બધી રેખાઓ બહાર કાઢો અને ચિત્ર જુઓ!';

  @override
  String get coachBlocked => 'અટકી ગઈ! રસ્તામાં બીજી રેખા હતી, એટલે એક ટીપું ગયું. રસ્તો જોવા રેખા દબાવી રાખો.';

  @override
  String get restartTitle => 'ફરી શરૂ કરવું છે?';

  @override
  String get restartBody => 'આ બોર્ડ પરની તમારી ચાલ જતી રહેશે.';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get buildFailedTitle => 'કંઈક ખોટું થયું';

  @override
  String get buildFailedBody => 'આ પઝલ બની શકી નહીં. બીજી પઝલ અજમાવો.';

  @override
  String get zoom => 'ઝૂમ';

  @override
  String pricePerMonth(String price) {
    return '$price/મહિને';
  }

  @override
  String get passTerms => 'તમે સ્ટોરમાં રદ ન કરો ત્યાં સુધી દર મહિને રિન્યૂ થાય છે.';

  @override
  String get purchaseDone => 'આભાર! તમારી ખરીદી તૈયાર છે.';

  @override
  String get purchasePending => 'તમારી ચુકવણી ચાલી રહી છે. પૂરી થતાં જ ખરીદી મળી જશે.';

  @override
  String get purchaseFailed => 'ખરીદી પૂરી થઈ નહીં. ફરી પ્રયાસ કરો.';

  @override
  String get notificationsBlocked => 'આ ઍપની સૂચનાઓ બંધ છે. ફોનના સેટિંગ્સમાં ચાલુ કરો.';

  @override
  String get photoFailed => 'આ ફોટો ખૂલી શક્યો નહીં.';

  @override
  String get tipIce => 'નવું: બરફવાળી રેખા! એક ટૅપથી બરફ તૂટશે, બીજા ટૅપથી રેખા બહાર જશે.';

  @override
  String get tipLocks => 'નવું: તાળાવાળી રેખા! પહેલાં ચાવીવાળી રેખા બહાર કાઢો, પછી એ જ રંગનું તાળું ખૂલશે.';

  @override
  String shareLevel(int number, String name, String time) {
    return 'મેં Exit Lines માં સ્તર $number ($name) $time માં ઉકેલ્યું! તમે વધુ ઝડપથી કરી શકો?';
  }

  @override
  String get calendar => 'રોજનું કૅલેન્ડર';

  @override
  String get calendarInfo => 'ચૂકી ગયેલા કોઈ પણ દિવસની પઝલ રમો. સળંગ રમત માટે ફક્ત આજની પઝલ ગણાય છે.';

  @override
  String monthProgress(int done, int total) {
    return '$total માંથી $done દિવસ ઉકેલ્યા';
  }

  @override
  String trophyInfo(int coins, int bricks) {
    return 'મહિનાના બધા દિવસ ઉકેલો અને ટ્રોફી જીતો: +$coins સિક્કા, +$bricks ઈંટો';
  }

  @override
  String get trophyWon => 'ટ્રોફી જીતી! આખો મહિનો ઉકેલાઈ ગયો.';

  @override
  String monthComplete(int coins, int bricks) {
    return 'મહિનો પૂર્ણ! ટ્રોફી જીતી: +$coins સિક્કા, +$bricks ઈંટો';
  }
}
