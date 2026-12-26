import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Muslim Kids Academy'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Learn, Play & Grow with Islam'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get navPlay;

  /// No description provided for @navStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get navStories;

  /// No description provided for @navJourney.
  ///
  /// In en, this message translates to:
  /// **'My Journey'**
  String get navJourney;

  /// No description provided for @onboardWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Muslim Kids Academy'**
  String get onboardWelcomeTitle;

  /// No description provided for @onboardWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Discover the beauty of Islam through fun and interactive learning.'**
  String get onboardWelcomeBody;

  /// No description provided for @onboardLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get onboardLearnTitle;

  /// No description provided for @onboardLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Explore Quran, Arabic, duas, Salah and Islamic teachings.'**
  String get onboardLearnBody;

  /// No description provided for @onboardPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get onboardPlayTitle;

  /// No description provided for @onboardPlayBody.
  ///
  /// In en, this message translates to:
  /// **'Enjoy educational games, puzzles, quizzes and learning activities.'**
  String get onboardPlayBody;

  /// No description provided for @onboardGrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get onboardGrowTitle;

  /// No description provided for @onboardGrowBody.
  ///
  /// In en, this message translates to:
  /// **'Celebrate learning achievements and build Islamic knowledge one step at a time.'**
  String get onboardGrowBody;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set things up'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For parents: these choices stay on this device only.'**
  String get setupSubtitle;

  /// No description provided for @ageGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Age group'**
  String get ageGroupLabel;

  /// No description provided for @ageGroup46.
  ///
  /// In en, this message translates to:
  /// **'4–6 years'**
  String get ageGroup46;

  /// No description provided for @ageGroup79.
  ///
  /// In en, this message translates to:
  /// **'7–9 years'**
  String get ageGroup79;

  /// No description provided for @ageGroup1012.
  ///
  /// In en, this message translates to:
  /// **'10–12 years'**
  String get ageGroup1012;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname (optional)'**
  String get nicknameLabel;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Little Star'**
  String get nicknameHint;

  /// No description provided for @nicknamePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Please use a nickname, not a full name.'**
  String get nicknamePrivacy;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose a friend'**
  String get avatarLabel;

  /// No description provided for @avatarName.
  ///
  /// In en, this message translates to:
  /// **'Avatar {number}'**
  String avatarName(int number);

  /// No description provided for @audioLabel.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audioLabel;

  /// No description provided for @narrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud narration'**
  String get narrationLabel;

  /// No description provided for @soundEffectsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffectsLabel;

  /// No description provided for @letsBegin.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin!'**
  String get letsBegin;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get greeting;

  /// No description provided for @greetingName.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum, {name}!'**
  String greetingName(String name);

  /// No description provided for @mascotPrompt.
  ///
  /// In en, this message translates to:
  /// **'What shall we learn today?'**
  String get mascotPrompt;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get continueLearning;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start your first lesson'**
  String get startLearning;

  /// No description provided for @startLearningBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a topic and begin your journey.'**
  String get startLearningBody;

  /// No description provided for @dailyActivity.
  ///
  /// In en, this message translates to:
  /// **'Today\'s activity'**
  String get dailyActivity;

  /// No description provided for @featuredStory.
  ///
  /// In en, this message translates to:
  /// **'Featured story'**
  String get featuredStory;

  /// No description provided for @featuredStoryBody.
  ///
  /// In en, this message translates to:
  /// **'Beautiful illustrated stories are on their way.'**
  String get featuredStoryBody;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get yourProgress;

  /// No description provided for @starsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stars yet} =1{1 star} other{{count} stars}}'**
  String starsCount(int count);

  /// No description provided for @lessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No lessons yet} =1{1 lesson done} other{{count} lessons done}}'**
  String lessonsCount(int count);

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @catLearnIslam.
  ///
  /// In en, this message translates to:
  /// **'Learn Islam'**
  String get catLearnIslam;

  /// No description provided for @catQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran Academy'**
  String get catQuran;

  /// No description provided for @catArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic Alphabet'**
  String get catArabic;

  /// No description provided for @catDuas.
  ///
  /// In en, this message translates to:
  /// **'Daily Duas'**
  String get catDuas;

  /// No description provided for @catSalah.
  ///
  /// In en, this message translates to:
  /// **'Learn Salah'**
  String get catSalah;

  /// No description provided for @catWudu.
  ///
  /// In en, this message translates to:
  /// **'Learn Wudu'**
  String get catWudu;

  /// No description provided for @catStories.
  ///
  /// In en, this message translates to:
  /// **'Islamic Stories'**
  String get catStories;

  /// No description provided for @catQuiz.
  ///
  /// In en, this message translates to:
  /// **'Islamic Quiz'**
  String get catQuiz;

  /// No description provided for @catGames.
  ///
  /// In en, this message translates to:
  /// **'Educational Games'**
  String get catGames;

  /// No description provided for @catRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan & Eid'**
  String get catRamadan;

  /// No description provided for @catManners.
  ///
  /// In en, this message translates to:
  /// **'Good Manners'**
  String get catManners;

  /// No description provided for @catNames.
  ///
  /// In en, this message translates to:
  /// **'Names of Allah'**
  String get catNames;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'This is being prepared'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We are carefully preparing and reviewing this section. It will be free for everyone, in sha Allah.'**
  String get comingSoonBody;

  /// No description provided for @learnHubTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn?'**
  String get learnHubTitle;

  /// No description provided for @playHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play and learn!'**
  String get playHubTitle;

  /// No description provided for @storiesHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Story library'**
  String get storiesHubTitle;

  /// No description provided for @journeyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Journey'**
  String get journeyTitle;

  /// No description provided for @journeyBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get journeyBadges;

  /// No description provided for @journeyBadgesBody.
  ///
  /// In en, this message translates to:
  /// **'Badges celebrate what you learn. Keep exploring!'**
  String get journeyBadgesBody;

  /// No description provided for @badgeArabicExplorer.
  ///
  /// In en, this message translates to:
  /// **'Arabic Explorer'**
  String get badgeArabicExplorer;

  /// No description provided for @badgeQuranLearner.
  ///
  /// In en, this message translates to:
  /// **'Quran Learner'**
  String get badgeQuranLearner;

  /// No description provided for @badgeDuaExplorer.
  ///
  /// In en, this message translates to:
  /// **'Dua Explorer'**
  String get badgeDuaExplorer;

  /// No description provided for @badgeStoryExplorer.
  ///
  /// In en, this message translates to:
  /// **'Story Explorer'**
  String get badgeStoryExplorer;

  /// No description provided for @badgeLittleScholar.
  ///
  /// In en, this message translates to:
  /// **'Little Scholar'**
  String get badgeLittleScholar;

  /// No description provided for @badgeKnowledgeStar.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Star'**
  String get badgeKnowledgeStar;

  /// No description provided for @badgePuzzleMaster.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Master'**
  String get badgePuzzleMaster;

  /// No description provided for @badgeRamadanExplorer.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Explorer'**
  String get badgeRamadanExplorer;

  /// No description provided for @badgeNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get badgeNotYet;

  /// No description provided for @parentsArea.
  ///
  /// In en, this message translates to:
  /// **'Parents Area'**
  String get parentsArea;

  /// No description provided for @parentalGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get parentalGateTitle;

  /// No description provided for @parentalGateQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is {a} × {b}?'**
  String parentalGateQuestion(int a, int b);

  /// No description provided for @parentalGateWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Here\'s a new one.'**
  String get parentalGateWrong;

  /// No description provided for @parentalGateEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get parentalGateEnter;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @reducedMotionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reducedMotionLabel;

  /// No description provided for @textSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeLabel;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A free, ad-free charitable project (Sadaqah Jariyah). No accounts, no tracking. Everything stays on this device.'**
  String get aboutBody;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data on this device'**
  String get deleteAllData;

  /// No description provided for @deleteAllDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes all profiles, progress and settings from this device. This cannot be undone.'**
  String get deleteAllDataConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @licensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences and credits'**
  String get licensesLabel;

  /// No description provided for @arabicLettersTitle.
  ///
  /// In en, this message translates to:
  /// **'Arabic Alphabet'**
  String get arabicLettersTitle;

  /// No description provided for @letterForms.
  ///
  /// In en, this message translates to:
  /// **'Letter shapes'**
  String get letterForms;

  /// No description provided for @formIsolated.
  ///
  /// In en, this message translates to:
  /// **'Alone'**
  String get formIsolated;

  /// No description provided for @formInitial.
  ///
  /// In en, this message translates to:
  /// **'Beginning'**
  String get formInitial;

  /// No description provided for @formMedial.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get formMedial;

  /// No description provided for @formFinal.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get formFinal;

  /// No description provided for @exampleWords.
  ///
  /// In en, this message translates to:
  /// **'Example word'**
  String get exampleWords;

  /// No description provided for @traceIt.
  ///
  /// In en, this message translates to:
  /// **'Trace it'**
  String get traceIt;

  /// No description provided for @quizIt.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quizIt;

  /// No description provided for @draftBadge.
  ///
  /// In en, this message translates to:
  /// **'DRAFT – not yet reviewed'**
  String get draftBadge;

  /// No description provided for @traceInstruction.
  ///
  /// In en, this message translates to:
  /// **'Trace the letter with your finger'**
  String get traceInstruction;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get reset;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'I\'m done'**
  String get check;

  /// No description provided for @traceGreat.
  ///
  /// In en, this message translates to:
  /// **'MashaAllah! Beautiful writing!'**
  String get traceGreat;

  /// No description provided for @traceTryMore.
  ///
  /// In en, this message translates to:
  /// **'Great effort! Try to trace the whole letter.'**
  String get traceTryMore;

  /// No description provided for @quizFindLetter.
  ///
  /// In en, this message translates to:
  /// **'Find the letter {name}'**
  String quizFindLetter(String name);

  /// No description provided for @quizWhichLetter.
  ///
  /// In en, this message translates to:
  /// **'Which letter is this?'**
  String get quizWhichLetter;

  /// No description provided for @quizStartsWith.
  ///
  /// In en, this message translates to:
  /// **'Which word starts with {letter}?'**
  String quizStartsWith(String letter);

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'MashaAllah!'**
  String get quizCorrect;

  /// No description provided for @quizTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again!'**
  String get quizTryAgain;

  /// No description provided for @quizDone.
  ///
  /// In en, this message translates to:
  /// **'Great effort!'**
  String get quizDone;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} right on the first try'**
  String quizScore(int correct, int total);

  /// No description provided for @backToLetters.
  ///
  /// In en, this message translates to:
  /// **'Back to letters'**
  String get backToLetters;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String questionOf(int n, int total);

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My favourites'**
  String get myFavorites;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavorite;

  /// No description provided for @howToSay.
  ///
  /// In en, this message translates to:
  /// **'How to say it'**
  String get howToSay;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get sourceLabel;

  /// No description provided for @translationNotes.
  ///
  /// In en, this message translates to:
  /// **'Translator’s notes (for parents and teachers)'**
  String get translationNotes;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopAudio;

  /// No description provided for @fromQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get fromQuran;

  /// No description provided for @repeatTimes.
  ///
  /// In en, this message translates to:
  /// **'Say it {count} times'**
  String repeatTimes(int count);

  /// No description provided for @practiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Hide the words and say it from memory {count} times.'**
  String practiceIntro(int count);

  /// No description provided for @learnedDua.
  ///
  /// In en, this message translates to:
  /// **'Well done! You learned this dua.'**
  String get learnedDua;

  /// No description provided for @hideWords.
  ///
  /// In en, this message translates to:
  /// **'Hide words'**
  String get hideWords;

  /// No description provided for @showWords.
  ///
  /// In en, this message translates to:
  /// **'Show words'**
  String get showWords;

  /// No description provided for @iSaidIt.
  ///
  /// In en, this message translates to:
  /// **'I said it!'**
  String get iSaidIt;

  /// No description provided for @fullSourceText.
  ///
  /// In en, this message translates to:
  /// **'Full text in the source (for parents and teachers)'**
  String get fullSourceText;

  /// No description provided for @versesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String versesCount(int count);

  /// No description provided for @verseN.
  ///
  /// In en, this message translates to:
  /// **'Verse {count}'**
  String verseN(int count);

  /// No description provided for @tapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to show'**
  String get tapToReveal;

  /// No description provided for @memorizeMode.
  ///
  /// In en, this message translates to:
  /// **'Memorise'**
  String get memorizeMode;

  /// No description provided for @memorizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Say each verse from memory, then tap it to check.'**
  String get memorizeHelp;

  /// No description provided for @iRecitedIt.
  ///
  /// In en, this message translates to:
  /// **'I can recite it!'**
  String get iRecitedIt;

  /// No description provided for @surahLearned.
  ///
  /// In en, this message translates to:
  /// **'MashaAllah! You learned this surah.'**
  String get surahLearned;

  /// No description provided for @quranSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Arabic: Uthmani script (King Fahd Complex).'**
  String get quranSourceNote;

  /// No description provided for @nameNumber.
  ///
  /// In en, this message translates to:
  /// **'Name {count} of 99'**
  String nameNumber(int count);

  /// No description provided for @inTheQuran.
  ///
  /// In en, this message translates to:
  /// **'In the Quran'**
  String get inTheQuran;

  /// No description provided for @nameLearned.
  ///
  /// In en, this message translates to:
  /// **'You learned this name!'**
  String get nameLearned;

  /// No description provided for @iLearnedIt.
  ///
  /// In en, this message translates to:
  /// **'I learned it!'**
  String get iLearnedIt;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get previous;

  /// No description provided for @lessonN.
  ///
  /// In en, this message translates to:
  /// **'Lesson {count}'**
  String lessonN(int count);

  /// No description provided for @stepN.
  ///
  /// In en, this message translates to:
  /// **'Step {count}'**
  String stepN(int count);

  /// No description provided for @startQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz time!'**
  String get startQuiz;

  /// No description provided for @backToLessons.
  ///
  /// In en, this message translates to:
  /// **'Back to lessons'**
  String get backToLessons;

  /// No description provided for @newQuestions.
  ///
  /// In en, this message translates to:
  /// **'New questions'**
  String get newQuestions;

  /// No description provided for @backToPlay.
  ///
  /// In en, this message translates to:
  /// **'Back to Play'**
  String get backToPlay;

  /// No description provided for @gameMemory.
  ///
  /// In en, this message translates to:
  /// **'Letter memory'**
  String get gameMemory;

  /// No description provided for @gameMemoryBody.
  ///
  /// In en, this message translates to:
  /// **'Find each letter and its name.'**
  String get gameMemoryBody;

  /// No description provided for @gameWuduOrder.
  ///
  /// In en, this message translates to:
  /// **'Wudu in order'**
  String get gameWuduOrder;

  /// No description provided for @gameSalahOrder.
  ///
  /// In en, this message translates to:
  /// **'Salah in order'**
  String get gameSalahOrder;

  /// No description provided for @gameOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the steps in the right order.'**
  String get gameOrderBody;

  /// No description provided for @backToGames.
  ///
  /// In en, this message translates to:
  /// **'Back to games'**
  String get backToGames;

  /// No description provided for @hiddenCard.
  ///
  /// In en, this message translates to:
  /// **'Hidden card'**
  String get hiddenCard;

  /// No description provided for @turnsUsed.
  ///
  /// In en, this message translates to:
  /// **'You finished in {count} turns'**
  String turnsUsed(int count);

  /// No description provided for @mistakesMade.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes!} =1{1 mistake} other{{count} mistakes}}'**
  String mistakesMade(int count);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String stepOf(int n, int total);

  /// No description provided for @storyFictionNote.
  ///
  /// In en, this message translates to:
  /// **'A made-up story to help us learn good manners.'**
  String get storyFictionNote;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
