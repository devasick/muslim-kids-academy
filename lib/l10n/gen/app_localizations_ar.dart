// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أكاديمية الأطفال المسلمين';

  @override
  String get tagline => 'تعلّم والعب وانمُ مع الإسلام';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLearn => 'تعلّم';

  @override
  String get navPlay => 'العب';

  @override
  String get navStories => 'القصص';

  @override
  String get navJourney => 'رحلتي';

  @override
  String get onboardWelcomeTitle => 'مرحبًا بك في أكاديمية الأطفال المسلمين';

  @override
  String get onboardWelcomeBody =>
      'اكتشف جمال الإسلام من خلال التعلّم الممتع والتفاعلي.';

  @override
  String get onboardLearnTitle => 'تعلّم';

  @override
  String get onboardLearnBody =>
      'استكشف القرآن والعربية والأدعية والصلاة وتعاليم الإسلام.';

  @override
  String get onboardPlayTitle => 'العب';

  @override
  String get onboardPlayBody =>
      'استمتع بالألعاب التعليمية والألغاز والمسابقات والأنشطة.';

  @override
  String get onboardGrowTitle => 'انمُ';

  @override
  String get onboardGrowBody =>
      'احتفل بإنجازاتك وابنِ معرفتك الإسلامية خطوة بخطوة.';

  @override
  String get next => 'التالي';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get back => 'رجوع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get setupTitle => 'لنبدأ الإعداد';

  @override
  String get setupSubtitle =>
      'للوالدين: تبقى هذه الاختيارات على هذا الجهاز فقط.';

  @override
  String get ageGroupLabel => 'الفئة العمرية';

  @override
  String get ageGroup46 => '٤–٦ سنوات';

  @override
  String get ageGroup79 => '٧–٩ سنوات';

  @override
  String get ageGroup1012 => '١٠–١٢ سنة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get nicknameLabel => 'اسم مستعار (اختياري)';

  @override
  String get nicknameHint => 'مثل: النجمة الصغيرة';

  @override
  String get nicknamePrivacy => 'يُرجى استخدام اسم مستعار وليس الاسم الكامل.';

  @override
  String get avatarLabel => 'اختر صديقًا';

  @override
  String avatarName(int number) {
    return 'الصورة الرمزية $number';
  }

  @override
  String get audioLabel => 'الصوت';

  @override
  String get narrationLabel => 'القراءة بصوت عالٍ';

  @override
  String get soundEffectsLabel => 'المؤثرات الصوتية';

  @override
  String get letsBegin => 'هيا نبدأ!';

  @override
  String get greeting => 'السلام عليكم';

  @override
  String greetingName(String name) {
    return 'السلام عليكم يا $name!';
  }

  @override
  String get mascotPrompt => 'ماذا سنتعلّم اليوم؟';

  @override
  String get continueLearning => 'تابع التعلّم';

  @override
  String get startLearning => 'ابدأ درسك الأول';

  @override
  String get startLearningBody => 'اختر موضوعًا وابدأ رحلتك.';

  @override
  String get dailyActivity => 'نشاط اليوم';

  @override
  String get featuredStory => 'قصة مميزة';

  @override
  String get featuredStoryBody => 'قصص مصوّرة جميلة في الطريق إليك.';

  @override
  String get yourProgress => 'تقدّمك';

  @override
  String starsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      many: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
      zero: 'لا نجوم بعد',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count درس مكتمل',
      many: '$count درسًا مكتملًا',
      few: '$count دروس مكتملة',
      two: 'درسان مكتملان',
      one: 'درس واحد مكتمل',
      zero: 'لا دروس بعد',
    );
    return '$_temp0';
  }

  @override
  String get exploreTitle => 'استكشف';

  @override
  String get catLearnIslam => 'تعلّم الإسلام';

  @override
  String get catQuran => 'أكاديمية القرآن';

  @override
  String get catArabic => 'الحروف العربية';

  @override
  String get catDuas => 'الأدعية اليومية';

  @override
  String get catSalah => 'تعلّم الصلاة';

  @override
  String get catWudu => 'تعلّم الوضوء';

  @override
  String get catStories => 'قصص إسلامية';

  @override
  String get catQuiz => 'مسابقة إسلامية';

  @override
  String get catGames => 'ألعاب تعليمية';

  @override
  String get catRamadan => 'رمضان والعيد';

  @override
  String get catManners => 'الأخلاق الحسنة';

  @override
  String get catNames => 'أسماء الله الحسنى';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get comingSoonTitle => 'نحن نجهّز هذا القسم';

  @override
  String get comingSoonBody =>
      'نعمل بعناية على إعداد هذا القسم ومراجعته. وسيكون مجانيًا للجميع إن شاء الله.';

  @override
  String get learnHubTitle => 'ماذا تحب أن تتعلّم؟';

  @override
  String get playHubTitle => 'هيا نلعب ونتعلّم!';

  @override
  String get storiesHubTitle => 'مكتبة القصص';

  @override
  String get journeyTitle => 'رحلتي';

  @override
  String get journeyBadges => 'الأوسمة';

  @override
  String get journeyBadgesBody => 'الأوسمة تحتفل بما تتعلّمه. واصل الاستكشاف!';

  @override
  String get badgeArabicExplorer => 'مستكشف العربية';

  @override
  String get badgeQuranLearner => 'متعلّم القرآن';

  @override
  String get badgeDuaExplorer => 'مستكشف الأدعية';

  @override
  String get badgeStoryExplorer => 'مستكشف القصص';

  @override
  String get badgeLittleScholar => 'العالِم الصغير';

  @override
  String get badgeKnowledgeStar => 'نجم المعرفة';

  @override
  String get badgePuzzleMaster => 'بطل الألغاز';

  @override
  String get badgeRamadanExplorer => 'مستكشف رمضان';

  @override
  String get badgeNotYet => 'لم يُكتسب بعد';

  @override
  String get parentsArea => 'ركن الوالدين';

  @override
  String get parentalGateTitle => 'اطلب من شخص بالغ';

  @override
  String parentalGateQuestion(int a, int b) {
    return 'كم يساوي $a × $b؟';
  }

  @override
  String get parentalGateWrong => 'ليست الإجابة الصحيحة. إليك سؤالًا جديدًا.';

  @override
  String get parentalGateEnter => 'إدخال';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get reducedMotionLabel => 'تقليل الحركة';

  @override
  String get textSizeLabel => 'حجم النص';

  @override
  String get aboutLabel => 'حول التطبيق';

  @override
  String get aboutBody =>
      'مشروع خيري مجاني بلا إعلانات (صدقة جارية). لا حسابات ولا تتبّع. كل شيء يبقى على هذا الجهاز.';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get deleteAllData => 'حذف جميع البيانات من هذا الجهاز';

  @override
  String get deleteAllDataConfirm =>
      'سيؤدي هذا إلى حذف جميع الملفات الشخصية والتقدّم والإعدادات من هذا الجهاز. لا يمكن التراجع عن ذلك.';

  @override
  String get delete => 'حذف';

  @override
  String get licensesLabel => 'تراخيص المصادر المفتوحة والشكر';

  @override
  String get arabicLettersTitle => 'الحروف العربية';

  @override
  String get letterForms => 'أشكال الحرف';

  @override
  String get formIsolated => 'منفرد';

  @override
  String get formInitial => 'في البداية';

  @override
  String get formMedial => 'في الوسط';

  @override
  String get formFinal => 'في النهاية';

  @override
  String get exampleWords => 'كلمة مثال';

  @override
  String get traceIt => 'تتبّع الحرف';

  @override
  String get quizIt => 'اختبار';

  @override
  String get draftBadge => 'مسودة – لم تُراجع بعد';

  @override
  String get traceInstruction => 'تتبّع الحرف بإصبعك';

  @override
  String get reset => 'ابدأ من جديد';

  @override
  String get check => 'انتهيت';

  @override
  String get traceGreat => 'ما شاء الله! كتابة جميلة!';

  @override
  String get traceTryMore => 'محاولة رائعة! حاول أن تتتبّع الحرف كله.';

  @override
  String quizFindLetter(String name) {
    return 'ابحث عن حرف $name';
  }

  @override
  String get quizWhichLetter => 'ما هذا الحرف؟';

  @override
  String quizStartsWith(String letter) {
    return 'أي كلمة تبدأ بحرف $letter؟';
  }

  @override
  String get quizCorrect => 'ما شاء الله!';

  @override
  String get quizTryAgain => 'حاول مرة أخرى!';

  @override
  String get quizDone => 'محاولة رائعة!';

  @override
  String quizScore(int correct, int total) {
    return '$correct من $total صحيحة من المحاولة الأولى';
  }

  @override
  String get backToLetters => 'العودة إلى الحروف';

  @override
  String get playAgain => 'العب مرة أخرى';

  @override
  String questionOf(int n, int total) {
    return 'السؤال $n من $total';
  }

  @override
  String get myFavorites => 'أدعيتي المفضلة';

  @override
  String get addFavorite => 'أضف إلى المفضلة';

  @override
  String get removeFavorite => 'احذف من المفضلة';

  @override
  String get howToSay => 'طريقة النطق بالحروف اللاتينية';

  @override
  String get meaning => 'المعنى';

  @override
  String get sourceLabel => 'المصدر';

  @override
  String get translationNotes => 'حواشي الترجمة (للوالدين والمعلمين)';

  @override
  String get listen => 'استمع';

  @override
  String get stopAudio => 'إيقاف';

  @override
  String get fromQuran => 'القرآن الكريم';

  @override
  String repeatTimes(int count) {
    return 'قُلها $count مرات';
  }

  @override
  String practiceIntro(int count) {
    return 'أخفِ الكلمات وقُلها من حفظك $count مرات.';
  }

  @override
  String get learnedDua => 'أحسنت! لقد حفظت هذا الدعاء.';

  @override
  String get hideWords => 'أخفِ الكلمات';

  @override
  String get showWords => 'أظهر الكلمات';

  @override
  String get iSaidIt => 'قلتها!';

  @override
  String get fullSourceText => 'النص الكامل في المصدر (للوالدين والمعلمين)';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String verseN(int count) {
    return 'الآية $count';
  }

  @override
  String get tapToReveal => 'اضغط لتظهر';

  @override
  String get memorizeMode => 'الحفظ';

  @override
  String get memorizeHelp => 'اقرأ كل آية من حفظك، ثم اضغط عليها لتتأكد.';

  @override
  String get iRecitedIt => 'أستطيع أن أقرأها!';

  @override
  String get surahLearned => 'ما شاء الله! لقد حفظت هذه السورة.';

  @override
  String get quranSourceNote => 'النص بالرسم العثماني (مجمع الملك فهد).';

  @override
  String nameNumber(int count) {
    return 'الاسم $count من ٩٩';
  }

  @override
  String get inTheQuran => 'في القرآن الكريم';

  @override
  String get nameLearned => 'لقد تعلمت هذا الاسم!';

  @override
  String get iLearnedIt => 'تعلمته!';

  @override
  String get previous => 'السابق';

  @override
  String lessonN(int count) {
    return 'الدرس $count';
  }

  @override
  String stepN(int count) {
    return 'الخطوة $count';
  }

  @override
  String get startQuiz => 'وقت الاختبار!';

  @override
  String get backToLessons => 'العودة إلى الدروس';

  @override
  String get newQuestions => 'أسئلة جديدة';

  @override
  String get backToPlay => 'العودة إلى اللعب';

  @override
  String get gameMemory => 'ذاكرة الحروف';

  @override
  String get gameMemoryBody => 'جِد كل حرف واسمه.';

  @override
  String get gameWuduOrder => 'رتّب الوضوء';

  @override
  String get gameSalahOrder => 'رتّب الصلاة';

  @override
  String get gameOrderBody => 'اضغط على الخطوات بالترتيب الصحيح.';

  @override
  String get backToGames => 'العودة إلى الألعاب';

  @override
  String get hiddenCard => 'بطاقة مخفية';

  @override
  String turnsUsed(int count) {
    return 'أنهيت اللعبة في $count محاولة';
  }

  @override
  String mistakesMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطأ',
      few: '$count أخطاء',
      two: 'خطآن',
      one: 'خطأ واحد',
      zero: 'بلا أخطاء!',
    );
    return '$_temp0';
  }

  @override
  String stepOf(int n, int total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get storyFictionNote => 'قصة من الخيال لنتعلم منها الأخلاق الحسنة.';
}
