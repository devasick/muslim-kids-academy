"""Build assets/content/duas/duas.json.

Hisn al-Muslim duas are transcribed from the English edition that IslamHouse.com allowed us to use,
each dua complete. English and transliteration are checked against the PDF text here. The PDF's
Arabic text layer is scrambled, so the Arabic was compared with the printed page by eye. Titles and
"when" hints are our own kid-friendly drafts and need review.

The PDF is not kept in this repository (publisher's request). Download the newest one first:
  https://islamhouse.com/en/books/39062/
  https://quranenc.com/api/v1/translation/sura/english_saheeh/<n> as q<n>.json for each surah used

Usage: python3 tool/build_duas.py <book.pdf> <dir with q<n>.json>   (needs pymupdf)
"""
import json
import pathlib
import sys

from excerpt import need, previous_reviews
from publishers import HISN, HISN_AUDIO, Book, SAHEEH, verse

BOOK, QURAN = Book(sys.argv[1]), pathlib.Path(sys.argv[2])
ROOT = pathlib.Path(__file__).resolve().parent.parent

CATS = [
    ('eating', 'Eating & drinking', 'الطعام والشراب'),
    ('sleep', 'Sleeping & waking', 'النوم والاستيقاظ'),
    ('home', 'Home & getting dressed', 'البيت واللباس'),
    ('mosque', 'The mosque', 'المسجد'),
    ('bathroom', 'Bathroom & wudu', 'الخلاء والوضوء'),
    ('travel', 'Travelling', 'السفر والركوب'),
    ('feelings', 'Feelings & protection', 'المشاعر والحماية'),
    ('everyday', 'Every day', 'كل يوم'),
    ('family', 'Parents & family', 'الوالدان والأسرة'),
]

# The part of the verse that the book quotes in the riding dua (43:13-14).
Q43 = 'سُبۡحَٰنَ' + verse(QURAN, '43:13')['arabic_text'].split('سُبۡحَٰنَ')[1] + ' ۝١٣ ' + verse(QURAN, '43:14')['arabic_text']

# (id, cat, chapter, number in the book, PDF pages, times to say it, arabic, english, translit,
#  title_en, title_ar, when_en, when_ar)
H = [
    ('before_eating', 'eating', 69, 178, '142', 1,
     'بِاسْمِ اللّٰهِ',
     'In the name of Allāh.',
     'Bismi l-lāh',
     'Before eating', 'قبل الطعام', 'Say it before you take your first bite.', 'قُلها قبل أن تبدأ الأكل.'),
    ('forgot_bismillah', 'eating', 69, 178, '142', 1,
     'بِاسْمِ اللّٰهِ فِي أَوَّلِهِ وَآخِرِهِ',
     'In the name of Allāh in the beginning and the end.',
     'Bismi l-lāhi fī awwalihi wa ākhirih',
     'If you forgot Bismillah', 'إذا نسيت التسمية', 'Say it when you remember, in the middle of your meal.', 'قُلها عندما تتذكر أثناء الأكل.'),
    ('bless_food', 'eating', 69, 179, '142-143', 1,
     'اللّٰهُمَّ بَارِكْ لَنَا فِيهِ، وَأَطْعِمْنَا خَيْرًا مِنْهُ',
     'O Allāh, bless us in it and provide us with something better.',
     'Allāhumma bārik lanā fīh, wa aṭʿimnā khayran minh',
     'Bless our food', 'بركة الطعام', 'Say it when Allah gives you food.', 'قُلها عندما يرزقك الله الطعام.'),
    ('after_eating', 'eating', 70, 180, '143', 1,
     'الحَمْدُ لِلّٰهِ الَّذِي أَطْعَمَنِي هَذَا، وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
     'All praise is for Allāh who fed me this and provided it for me without any power or strength from myself.',
     'Al-ḥamdu li-l-lāhi l-ladhī aṭʿamanī hādhā wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwa',
     'After eating', 'بعد الطعام', 'Say it when you finish your meal.', 'قُلها عندما تنتهي من الأكل.'),
    ('before_sleep', 'sleep', 28, 105, '97', 1,
     'بِاسْمِكَ اللّٰهُمَّ أَمُوتُ وَأَحْيَا',
     'In Your Name, O Allāh, I die and I live.',
     'Bi-smika l-lāhumma amūtu wa aḥyā',
     'Before sleeping', 'قبل النوم', 'Say it in bed before you fall asleep.', 'قُلها في فراشك قبل أن تنام.'),
    ('sleep_protect', 'sleep', 28, 104, '97', 3,
     'اللّٰهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
     'O Allāh, save me from Your punishment on the Day You shall resurrect Your slaves.',
     'Allāhumma qinī ʿadhābaka yawma tabʿathu ʿibādak',
     'Lying down to sleep', 'عند الاضطجاع للنوم', 'Say it when you lie down to sleep.', 'قُلها عندما تستلقي للنوم.'),
    ('waking_up', 'sleep', 1, 1, '13', 1,
     'الحَمْدُ لِلّٰهِ الَّذِي أَحْيَانَا بَعْدَمَا أَمَاتَنَا، وَإِلَيْهِ النُّشُورُ',
     'Praise be to Allāh Who gave us life after He caused us to die and to Him is the return.',
     'Al-ḥamdu li-l-lāhi l-ladhī aḥyānā baʿda mā amātanā wa ilayhi n-nushūr',
     'Waking up', 'عند الاستيقاظ', 'Say it as soon as you wake up.', 'قُلها عندما تستيقظ من النوم.'),
    ('entering_home', 'home', 11, 18, '26-27', 1,
     'بِاسْمِ اللّٰهِ وَلَجْنَا، وَبِاسْمِ اللّٰهِ خَرَجْنَا، وَعَلَى اللّٰهِ رَبِّنَا تَوَكَّلْنَا',
     'In the name of Allāh we enter, in the name of Allāh we leave, and upon Allāh, our Lord, we depend.',
     'Bismi l-lāhi walajnā, wa bismi l-lāhi kharajnā, wa ʿalā l-lāhi rabbinā tawakkalnā',
     'Entering the home', 'عند دخول البيت', 'Say it when you come into your home, then say salam to your family.', 'قُلها عند دخول البيت، ثم سلِّم على أهلك.'),
    ('leaving_home', 'home', 10, 16, '25', 1,
     'بِاسْمِ اللّٰهِ، تَوَكَّلْتُ عَلَى اللّٰهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ',
     'In the name of Allah, I place my trust in Allah. There is no power and no might except with Allah.',
     'Bismi l-lāh, tawakkaltu ʿalā l-lāh, wa lā ḥawla wa lā quwwata illā bi-l-lāh',
     'Leaving the home', 'عند الخروج من البيت', 'Say it when you go out of the door.', 'قُلها عندما تخرج من البيت.'),
    ('getting_dressed', 'home', 2, 5, '20-21', 1,
     'الحَمْدُ لِلّٰهِ الَّذِي كَسَانِي هَذَا (الثَّوْبَ)، وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ...',
     'Praise is to Allāh Who has clothed me with this (garment) and provided me with it, though I was powerless myself and incapable.',
     'Al-ḥamdu li-l-lāhi l-ladhī kasānī hādhā th-thawba wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwa',
     'Getting dressed', 'عند لبس الثوب', 'Say it when you put on your clothes.', 'قُلها عندما تلبس ثيابك.'),
    ('entering_mosque', 'mosque', 13, 20, '29-30', 1,
     'أَعُوذُ بِاللّٰهِ العَظِيمِ، وَبِوَجْهِهِ الكَرِيمِ، وَسُلْطَانِهِ القَدِيمِ، مِنَ الشَّيْطَانِ الرَّجِيمِ، [بِاسْمِ اللّٰهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللّٰهِ]، اللّٰهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
     'I seek refuge in Almighty Allāh, by His Noble Face, by His primordial power, from Satan the outcast. [In the name of Allāh, may blessings] [and peace be upon the Messenger of Allāh.] [O Allāh, open before me the doors of Your Mercy.]',
     'Aʿūdhu bi-l-lāhi l-ʿaẓīm, wa bi-wajhihi l-karīm, wa sulṭānihi l-qadīm, min ash-shayṭāni r-rajīm. bismi l-lāh, wa ṣ-ṣalātu wa s-salāmu ʿalā rasūli l-lāh. Allāhumma ftaḥ-lī abwāba raḥmatik',
     'Entering the mosque', 'عند دخول المسجد', 'Step in with your right foot first and say it.', 'ادخل برجلك اليمنى وقُلها.'),
    ('leaving_mosque', 'mosque', 14, 21, '30', 1,
     'بِاسْمِ اللّٰهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللّٰهِ، اللّٰهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ، اللّٰهُمَّ اعْصِمْنِي مِنَ الشَّيْطَانِ الرَّجِيمِ',
     'In the name of Allāh, may peace and blessings be upon the Messenger of Allāh. O Allāh, I ask for Your favor, O Allāh, protect me from Satan the outcast.',
     'Bismi l-lāh, wa ṣ-ṣalātu wa s-salāmu ʿalā rasūli l-lāh. Allāhumma innī asʾaluka min faḍlik. Allāhumma ʿṣimnī min ash-shayṭāni r-rajīm.',
     'Leaving the mosque', 'عند الخروج من المسجد', 'Step out with your left foot first and say it.', 'اخرج برجلك اليسرى وقُلها.'),
    ('entering_bathroom', 'bathroom', 6, 10, '23', 1,
     '[بِاسْمِ اللّٰهِ]، اللّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الخُبُثِ وَالخَبَائِثِ',
     '[In the Name of Allāh.] O Allāh, I seek refuge with You from the male and female devils.',
     '[bismi l-lāh]. allāhumma innī aʿūdhu bika min al-khubthi wa l-khabāʾith',
     'Entering the bathroom', 'عند دخول الخلاء', 'Say it before you go into the bathroom.', 'قُلها قبل أن تدخل الخلاء.'),
    ('leaving_bathroom', 'bathroom', 7, 11, '23', 1,
     'غُفْرَانَكَ',
     '[I seek] Your forgiveness.',
     'Ghufrānak',
     'Leaving the bathroom', 'عند الخروج من الخلاء', 'Say it when you come out of the bathroom.', 'قُلها عندما تخرج من الخلاء.'),
    ('before_wudu', 'bathroom', 8, 12, '24', 1,
     'بِاسْمِ اللّٰهِ',
     'In the Name of Allāh.',
     'Bismi l-lāh',
     'Before wudu', 'قبل الوضوء', 'Say it before you start washing for wudu.', 'قُلها قبل أن تبدأ الوضوء.'),
    ('after_wudu', 'bathroom', 9, 13, '24', 1,
     'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ...',
     'I bear witness that none has the right to be worshipped but Allāh alone, Who has no partner, and I bear witness that Muḥammad is His slave and His Messenger.',
     'Ash-hadu an lā ilāha illā l-lāh waḥdahu lā sharīka lah wa ash-hadu anna muḥammadan ʿabduhu wa rasūluh',
     'After wudu', 'بعد الوضوء', 'Say it when you finish wudu.', 'قُلها عندما تنتهي من الوضوء.'),
    ('after_wudu_2', 'bathroom', 9, 14, '24-25', 1,
     'اللّٰهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ، وَاجْعَلْنِي مِنَ المُتَطَهِّرِينَ',
     'O Allāh, make me among those who turn to You in repentance, and make me among those who get purified.',
     'Allāhumma jʿalnī min at-tawwābīna wa jʿalnī min almutaṭahhirīn',
     'After wudu (2)', 'بعد الوضوء (٢)', 'You can also say this after wudu.', 'وتقول أيضًا بعد الوضوء.'),
    ('riding', 'travel', 95, 206, '157-158', 1,
     'بِاسْمِ اللّٰهِ، وَالحَمْدُ لِلّٰهِ، ﴿{Q43}﴾، الحَمْدُ لِلّٰهِ، الحَمْدُ لِلّٰهِ، الحَمْدُ لِلّٰهِ، اللّٰهُ أَكْبَرُ، اللّٰهُ أَكْبَرُ، اللّٰهُ أَكْبَرُ، سُبْحَانَكَ اللّٰهُمَّ إِنِّي ظَلَمْتُ نَفْسِي؛ فَاغْفِرْ لِي؛ فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
     'In the name of Allāh, and all praise is due to Allāh. Exalted is the One Who has provided this for us, though we could not have obtained it by our own power. Surely, to our Lord we shall return. All praise is due to Allāh, all praise is due to Allāh. Allāh is the Greatest, Allāh is the Greatest, Allāh is the Greatest. Exalted are you, O Allāh. I have wronged myself, so forgive me - for none forgives sins except You.',
     'Bismi l-lāh. al-ḥamdu li-l-lāh. subḥān al-ladhī sakhkhara lanā hādhā wa mā kunnā lahu muqrinīna wa innā ilā rabbinā la-munqalibūn. al-ḥamdu li-l-lāh, al-ḥamdu li-l-lāh, al-ḥamdu li-l-lāh. allāhu akbar, allāhu akbar, allāhu akbar. subḥānaka l-lāhumma innī ẓalamtu nafsī, fa-ghfir-lī fa-innahu lā yaghfiru dh-dhunūba illā ant',
     'Riding in a car or bus', 'عند الركوب', 'Say it when you sit in a car, bus, train or plane.', 'قُلها عندما تركب السيارة أو الحافلة أو الطائرة.'),
    ('anger', 'feelings', 82, 193, '150', 1,
     'أَعُوذُ بِاللّٰهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
     'I seek refuge in Allāh from Satan the Outcast.',
     'Aʿūdhu bi-l-lāhi min ash-shayṭāni r-rajīm',
     'When you feel angry', 'عند الغضب', 'Say it when you feel angry, and try to calm down.', 'قُلها عندما تغضب، وحاول أن تهدأ.'),
    ('frightened', 'feelings', 126, 245, '182', 1,
     'لَا إِلَهَ إِلَّا اللّٰهُ!',
     'There is no deity worthy of worship except Allāh.',
     'Lā ilāha illā l-lāh',
     'When you feel scared', 'عند الخوف', 'Say it when something scares you.', 'قُلها عندما تشعر بالخوف.'),
    ('forgiveness', 'feelings', 129, 250, '185', 1,
     'أَسْتَغْفِرُ اللّٰهَ العَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الحَيَّ القَيُّومَ وَأَتُوبُ إِلَيْهِ',
     'I seek the forgiveness of Allāh the Mighty, with Whom there is no deity worthy of worship except Him, the Living, the Eternal, and I repent to Him,',
     'Astaghfiru l-lāha l-ʿaẓīma l-ladhī lā ilāha illā huwa l-ḥayyu l-qayyūm, wa atūbu ilayh',
     'Saying sorry to Allah', 'الاستغفار', 'Say it when you made a mistake and want Allah to forgive you.', 'قُلها عندما تخطئ وتريد أن يغفر الله لك.'),
    ('pleased', 'everyday', 27, 87, '83-84', 3,
     'رَضِيتُ بِاللّٰهِ رَبًّا، وَبِالإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
     'I am pleased with Allāh as my Lord, with Islam as my religion, and with Muḥammad (ﷺ) as my Prophet.',
     'Raḍītu bi-l-lāhi rabbā, wa bi-l-islāmi dīnā, wa bi-muḥammadin nabiyyā',
     'Morning and evening', 'في الصباح والمساء', 'Say it three times in the morning and in the evening.', 'قُلها ثلاث مرات في الصباح والمساء.'),
    ('sneezing', 'everyday', 77, 188, '147', 1,
     'الحَمْدُ لِلّٰهِ',
     'All praises and thanks are due to Allāh.',
     'Al-ḥamdu li-l-lāh',
     'When you sneeze', 'عند العطاس', 'Say it after you sneeze.', 'قُلها بعد أن تعطس.'),
    ('sneeze_reply', 'everyday', 77, 188, '148', 1,
     'يَرْحَمُكَ اللّٰهُ',
     'May Allāh have mercy upon you.',
     'Yarḥamuka l-lāh',
     'When someone sneezes', 'إذا عطس غيرك', 'Say it when someone sneezes and says Alhamdulillah.', 'قُلها لمن عطس وقال: الحمد لله.'),
    ('sneeze_answer', 'everyday', 77, 188, '148', 1,
     'يَهْدِيكُمُ اللّٰهُ، وَيُصْلِحُ بَالَكُمْ',
     'May Allāh guide you and set your affairs in order.',
     'Yahdīkumu l-lāhu wa yuṣliḥu bālakum',
     'Answering after a sneeze', 'الرد بعد العطاس', 'Say it back when someone says Yarhamukallah to you.', 'قُلها لمن قال لك: يرحمك الله.'),
    ('thanks', 'everyday', 87, 198, '153', 1,
     'جَزَاكَ اللّٰهُ خَيْرًا',
     'May Allāh reward you with good.',
     'Jazāka l-lāhu khayrā',
     'Saying thank you', 'عند الشكر', 'Say it when someone is kind to you or helps you.', 'قُلها لمن أحسن إليك أو ساعدك.'),
    ('rain', 'everyday', 64, 172, '139', 1,
     'اللّٰهُمَّ صَيِّبًا نَافِعًا',
     'O Allāh, (bring) beneficial rain clouds.',
     'Allāhumma ṣayyiban nāfiʿā',
     'When it rains', 'عند نزول المطر', 'Say it when you see the rain falling.', 'قُلها عندما ترى المطر ينزل.'),
    ('breaking_fast', 'everyday', 68, 176, '141', 1,
     'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ العُرُوقُ، وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللّٰهُ',
     'Thirst has subsided, the veins have moistened, and the reward is confirmed, if Allāh wills.',
     'Dhahaba ẓ-ẓamaʾu wa btallati l-ʿurūqu wa thabata l-ajru in shāʾa l-lāh',
     'Breaking the fast', 'عند الإفطار', 'Say it after you break your fast in Ramadan.', 'قُلها بعد أن تفطر في رمضان.'),
]

# Passages where the book prints more than the words to say.
PASSAGE = {
    'entering_home': (
        'بِاسْمِ اللّٰهِ وَلَجْنَا، وَبِاسْمِ اللّٰهِ خَرَجْنَا، وَعَلَى اللّٰهِ رَبِّنَا تَوَكَّلْنَا، ثُمَّ لْيُسَلِّمْ عَلَى أَهْلِهِ',
        'In the name of Allāh we enter, in the name of Allāh we leave, and upon Allāh, our Lord, we depend. '
        'Then say as-salāmu ʿalaykum to those present.'),
    'forgiveness': (
        'مَنْ قَالَ: أَسْتَغْفِرُ اللّٰهَ العَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الحَيَّ القَيُّومَ وَأَتُوبُ إِلَيْهِ، '
        'غَفَرَ اللّٰهُ لَهُ وَإِنْ كَانَ فَرَّ مِنَ الزَّحْفِ',
        'Allāh’s Messenger (ﷺ) said, “Whoever says,', '‘I seek the forgiveness of Allāh the Mighty, with Whom there is '
        'no deity worthy of worship except Him, the Living, the Eternal, and I repent to Him,’ Allāh will forgive him '
        'even if he has deserted the army’s ranks.”'),
}

# (id, cat, surah, ayah, arabic substring, english substring, translit, title_en, title_ar, when_en, when_ar)
Q = [
    ('parents_mercy', 'family', 17, 24, 'رَّبِّ ٱرۡحَمۡهُمَا كَمَا رَبَّيَانِي صَغِيرٗا', 'My Lord, have mercy upon them as they brought me up [when I was] small.',
     'Rabbir-hamhuma kama rabbayani saghira', 'For my parents', 'للوالدين', 'Say it for your mum and dad, any time.', 'ادعُ بها لأمك وأبيك في أي وقت.'),
    ('family_forgive', 'family', 14, 41, 'رَبَّنَا ٱغۡفِرۡ لِي وَلِوَٰلِدَيَّ وَلِلۡمُؤۡمِنِينَ يَوۡمَ يَقُومُ ٱلۡحِسَابُ',
     'Our Lord, forgive me and my parents and the believers the Day the account is established',
     'Rabbanagh-fir li wa liwalidayya wa lil-mu\'minina yawma yaqumul-hisab', 'Forgive me and my family', 'المغفرة لي ولوالديّ',
     'Ask Allah to forgive you, your parents and all believers.', 'اطلب من الله المغفرة لك ولوالديك وللمؤمنين.'),
    ('knowledge', 'family', 20, 114, 'رَّبِّ زِدۡنِي عِلۡمٗا', 'My Lord, increase me in knowledge', 'Rabbi zidni \'ilma',
     'Before learning', 'قبل التعلم', 'Say it before you study or go to school.', 'قُلها قبل أن تذاكر أو تذهب إلى المدرسة.'),
    ('good_both', 'everyday', 2, 201, 'رَبَّنَآ ءَاتِنَا فِي ٱلدُّنۡيَا حَسَنَةٗ وَفِي ٱلۡأٓخِرَةِ حَسَنَةٗ وَقِنَا عَذَابَ ٱلنَّارِ',
     'Our Lord, give us in this world [that which is] good and in the Hereafter [that which is] good and protect us from the punishment of the Fire',
     'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina \'adhaban-nar', 'Good in both worlds', 'خير الدنيا والآخرة',
     'A dua you can make any time.', 'دعاء تدعو به في أي وقت.'),
]

out = []
for (i, cat, ch, no, pages, count, a, e, tr, te, ta, we, wa) in H:
    BOOK.check(e, pages, i)
    BOOK.check(tr, pages, i)
    d = dict(id=i, cat=cat, arabic=a.replace('{Q43}', Q43), english=e, translit=tr, title_en=te, title_ar=ta, when_en=we,
             when_ar=wa, count=count, source=dict(HISN, ref=f'chapter {ch}, no. {no}'))
    if i in PASSAGE:
        d['source_text'] = dict(ar=PASSAGE[i][0], en=' '.join(PASSAGE[i][1:]))
        for part in PASSAGE[i][1:]:
            BOOK.check(part, pages, i)
    if (ROOT / f'assets/audio/duas/{i}.mp3').exists():
        d.update(audio=f'audio/duas/{i}.mp3', audio_source=HISN_AUDIO)
    d['review'] = dict(status='draft', reviewer=None, date=None,
                       notes='Text as published by IslamHouse.com; title and when-to-say are drafts.')
    out.append(d)
for (i, cat, s, v, a, e, tr, te, ta, we, wa) in Q:
    x = verse(QURAN, f'{s}:{v}')
    a, e = need(a, x['arabic_text'], i), need(e, x['translation'], i)
    out.append(dict(id=i, cat=cat, arabic=a, english=e, translit=tr, title_en=te, title_ar=ta, when_en=we, when_ar=wa, count=1,
                    quranic=True, source=dict(SAHEEH, type='quran', title='Quran', ref=f'{s}:{v}'),
                    source_text=dict(ar=x['arabic_text'], en='\n'.join(filter(None, [x['translation'], x['footnotes']]))),
                    review=dict(status='draft', reviewer=None, date=None,
                                notes='Uthmani text and Saheeh International as published on QuranEnc.com; '
                                      'title, when-to-say and transliteration are drafts.')))
assert len({d['id'] for d in out}) == len(out)
dest = ROOT / 'assets/content/duas/duas.json'
old = previous_reviews(dest, 'duas', 'id')
for d in out:
    d['review'] = old.get(d['id'], d['review'])
dest.write_text(json.dumps(dict(
    _about='Generated by tool/build_duas.py. Do not edit Arabic/English by hand.',
    categories=[dict(id=c, en=e, ar=a) for c, e, a in CATS],
    duas=out), ensure_ascii=False, indent=1) + '\n')
print(len(out), 'duas ->', dest)
