// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Muslim Kids Academy';

  @override
  String get tagline => 'Learn, Play & Grow with Islam';

  @override
  String get navHome => 'Home';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPlay => 'Play';

  @override
  String get navStories => 'Stories';

  @override
  String get navJourney => 'My Journey';

  @override
  String get onboardWelcomeTitle => 'Welcome to Muslim Kids Academy';

  @override
  String get onboardWelcomeBody =>
      'Discover the beauty of Islam through fun and interactive learning.';

  @override
  String get onboardLearnTitle => 'Learn';

  @override
  String get onboardLearnBody =>
      'Explore Quran, Arabic, duas, Salah and Islamic teachings.';

  @override
  String get onboardPlayTitle => 'Play';

  @override
  String get onboardPlayBody =>
      'Enjoy educational games, puzzles, quizzes and learning activities.';

  @override
  String get onboardGrowTitle => 'Grow';

  @override
  String get onboardGrowBody =>
      'Celebrate learning achievements and build Islamic knowledge one step at a time.';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get setupTitle => 'Let\'s set things up';

  @override
  String get setupSubtitle =>
      'For parents: these choices stay on this device only.';

  @override
  String get ageGroupLabel => 'Age group';

  @override
  String get ageGroup46 => '4–6 years';

  @override
  String get ageGroup79 => '7–9 years';

  @override
  String get ageGroup1012 => '10–12 years';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get nicknameLabel => 'Nickname (optional)';

  @override
  String get nicknameHint => 'e.g. Little Star';

  @override
  String get nicknamePrivacy => 'Please use a nickname, not a full name.';

  @override
  String get avatarLabel => 'Choose a friend';

  @override
  String avatarName(int number) {
    return 'Avatar $number';
  }

  @override
  String get audioLabel => 'Audio';

  @override
  String get narrationLabel => 'Read-aloud narration';

  @override
  String get soundEffectsLabel => 'Sound effects';

  @override
  String get letsBegin => 'Let\'s begin!';

  @override
  String get greeting => 'Assalamu Alaikum';

  @override
  String greetingName(String name) {
    return 'Assalamu Alaikum, $name!';
  }

  @override
  String get mascotPrompt => 'What shall we learn today?';

  @override
  String get continueLearning => 'Continue learning';

  @override
  String get startLearning => 'Start your first lesson';

  @override
  String get startLearningBody => 'Pick a topic and begin your journey.';

  @override
  String get dailyActivity => 'Today\'s activity';

  @override
  String get featuredStory => 'Featured story';

  @override
  String get featuredStoryBody =>
      'Beautiful illustrated stories are on their way.';

  @override
  String get yourProgress => 'Your progress';

  @override
  String starsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
      zero: 'No stars yet',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons done',
      one: '1 lesson done',
      zero: 'No lessons yet',
    );
    return '$_temp0';
  }

  @override
  String get exploreTitle => 'Explore';

  @override
  String get catLearnIslam => 'Learn Islam';

  @override
  String get catQuran => 'Quran Academy';

  @override
  String get catArabic => 'Arabic Alphabet';

  @override
  String get catDuas => 'Daily Duas';

  @override
  String get catSalah => 'Learn Salah';

  @override
  String get catWudu => 'Learn Wudu';

  @override
  String get catStories => 'Islamic Stories';

  @override
  String get catQuiz => 'Islamic Quiz';

  @override
  String get catGames => 'Educational Games';

  @override
  String get catRamadan => 'Ramadan & Eid';

  @override
  String get catManners => 'Good Manners';

  @override
  String get catNames => 'Names of Allah';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonTitle => 'This is being prepared';

  @override
  String get comingSoonBody =>
      'We are carefully preparing and reviewing this section. It will be free for everyone, in sha Allah.';

  @override
  String get learnHubTitle => 'What would you like to learn?';

  @override
  String get playHubTitle => 'Let\'s play and learn!';

  @override
  String get storiesHubTitle => 'Story library';

  @override
  String get journeyTitle => 'My Journey';

  @override
  String get journeyBadges => 'Badges';

  @override
  String get journeyBadgesBody =>
      'Badges celebrate what you learn. Keep exploring!';

  @override
  String get badgeArabicExplorer => 'Arabic Explorer';

  @override
  String get badgeQuranLearner => 'Quran Learner';

  @override
  String get badgeDuaExplorer => 'Dua Explorer';

  @override
  String get badgeStoryExplorer => 'Story Explorer';

  @override
  String get badgeLittleScholar => 'Little Scholar';

  @override
  String get badgeKnowledgeStar => 'Knowledge Star';

  @override
  String get badgePuzzleMaster => 'Puzzle Master';

  @override
  String get badgeRamadanExplorer => 'Ramadan Explorer';

  @override
  String get badgeNotYet => 'Not earned yet';

  @override
  String get parentsArea => 'Parents Area';

  @override
  String get parentalGateTitle => 'Ask a grown-up';

  @override
  String parentalGateQuestion(int a, int b) {
    return 'What is $a × $b?';
  }

  @override
  String get parentalGateWrong => 'Not quite. Here\'s a new one.';

  @override
  String get parentalGateEnter => 'Enter';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get reducedMotionLabel => 'Reduce motion';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String get aboutLabel => 'About';

  @override
  String get aboutBody =>
      'A free, ad-free charitable project (Sadaqah Jariyah). No accounts, no tracking. Everything stays on this device.';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get deleteAllData => 'Delete all data on this device';

  @override
  String get deleteAllDataConfirm =>
      'This removes all profiles, progress and settings from this device. This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get licensesLabel => 'Open-source licences and credits';

  @override
  String get arabicLettersTitle => 'Arabic Alphabet';

  @override
  String get letterForms => 'Letter shapes';

  @override
  String get formIsolated => 'Alone';

  @override
  String get formInitial => 'Beginning';

  @override
  String get formMedial => 'Middle';

  @override
  String get formFinal => 'End';

  @override
  String get exampleWords => 'Example word';

  @override
  String get traceIt => 'Trace it';

  @override
  String get quizIt => 'Quiz';

  @override
  String get draftBadge => 'DRAFT – not yet reviewed';

  @override
  String get traceInstruction => 'Trace the letter with your finger';

  @override
  String get reset => 'Start again';

  @override
  String get check => 'I\'m done';

  @override
  String get traceGreat => 'MashaAllah! Beautiful writing!';

  @override
  String get traceTryMore => 'Great effort! Try to trace the whole letter.';

  @override
  String quizFindLetter(String name) {
    return 'Find the letter $name';
  }

  @override
  String get quizWhichLetter => 'Which letter is this?';

  @override
  String quizStartsWith(String letter) {
    return 'Which word starts with $letter?';
  }

  @override
  String get quizCorrect => 'MashaAllah!';

  @override
  String get quizTryAgain => 'Try again!';

  @override
  String get quizDone => 'Great effort!';

  @override
  String quizScore(int correct, int total) {
    return '$correct of $total right on the first try';
  }

  @override
  String get backToLetters => 'Back to letters';

  @override
  String get playAgain => 'Play again';

  @override
  String questionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get myFavorites => 'My favourites';

  @override
  String get addFavorite => 'Add to favourites';

  @override
  String get removeFavorite => 'Remove from favourites';

  @override
  String get howToSay => 'How to say it';

  @override
  String get meaning => 'Meaning';

  @override
  String get sourceLabel => 'Source';

  @override
  String get translationNotes =>
      'Translator’s notes (for parents and teachers)';

  @override
  String get listen => 'Listen';

  @override
  String get stopAudio => 'Stop';

  @override
  String get fromQuran => 'Quran';

  @override
  String repeatTimes(int count) {
    return 'Say it $count times';
  }

  @override
  String practiceIntro(int count) {
    return 'Hide the words and say it from memory $count times.';
  }

  @override
  String get learnedDua => 'Well done! You learned this dua.';

  @override
  String get hideWords => 'Hide words';

  @override
  String get showWords => 'Show words';

  @override
  String get iSaidIt => 'I said it!';

  @override
  String get fullSourceText =>
      'Full text in the source (for parents and teachers)';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String verseN(int count) {
    return 'Verse $count';
  }

  @override
  String get tapToReveal => 'Tap to show';

  @override
  String get memorizeMode => 'Memorise';

  @override
  String get memorizeHelp =>
      'Say each verse from memory, then tap it to check.';

  @override
  String get iRecitedIt => 'I can recite it!';

  @override
  String get surahLearned => 'MashaAllah! You learned this surah.';

  @override
  String get quranSourceNote => 'Arabic: Uthmani script (King Fahd Complex).';

  @override
  String nameNumber(int count) {
    return 'Name $count of 99';
  }

  @override
  String get inTheQuran => 'In the Quran';

  @override
  String get nameLearned => 'You learned this name!';

  @override
  String get iLearnedIt => 'I learned it!';

  @override
  String get previous => 'Back';

  @override
  String lessonN(int count) {
    return 'Lesson $count';
  }

  @override
  String stepN(int count) {
    return 'Step $count';
  }

  @override
  String get startQuiz => 'Quiz time!';

  @override
  String get backToLessons => 'Back to lessons';

  @override
  String get newQuestions => 'New questions';

  @override
  String get backToPlay => 'Back to Play';

  @override
  String get gameMemory => 'Letter memory';

  @override
  String get gameMemoryBody => 'Find each letter and its name.';

  @override
  String get gameWuduOrder => 'Wudu in order';

  @override
  String get gameSalahOrder => 'Salah in order';

  @override
  String get gameOrderBody => 'Tap the steps in the right order.';

  @override
  String get backToGames => 'Back to games';

  @override
  String get hiddenCard => 'Hidden card';

  @override
  String turnsUsed(int count) {
    return 'You finished in $count turns';
  }

  @override
  String mistakesMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes!',
    );
    return '$_temp0';
  }

  @override
  String stepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get storyFictionNote =>
      'A made-up story to help us learn good manners.';
}
