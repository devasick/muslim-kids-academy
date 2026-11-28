"""Build assets/content/duas/duas.json from verified sources.

Arabic and English are copied as exact substrings of the source texts (the script fails
otherwise), so nothing religious is typed from memory. Titles, "when" hints and
transliterations are our own kid-friendly drafts and need scholar review.

Sources:
  Hisn al-Muslim (Sa'id al-Qahtani) via github.com/yousefasalya/islamic-pro-azkar-api (MIT)
  Quran Uthmani text + Saheeh International via npm quran-json 3.1.2 (licence file: CC BY-SA 4.0)

Usage: python3 tool/build_duas.py <azkar-api-dir> <quran-json-dist-dir>
"""
import json
import pathlib
import sys

from excerpt import need, previous_reviews

HISN, QURAN = map(pathlib.Path, sys.argv[1:3])
ar = {c['id']: c for c in json.loads((HISN / 'data/ar.json').read_text())}
en = {c['id']: c for c in json.loads((HISN / 'data/en.json').read_text())}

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

# (id, cat, chapter, item, arabic substring, english substring, translit, title_en, title_ar, when_en, when_ar)
H = [
    ('before_eating', 'eating', 69, 0, 'بِسْمِ اللَّهِ', 'Bismil-lah', 'Bismillah',
     'Before eating', 'قبل الطعام', 'Say it before you take your first bite.', 'قُلها قبل أن تبدأ الأكل.'),
    ('forgot_bismillah', 'eating', 69, 0, 'بسمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ', 'In the name of Allah in it’s beginning and end',
     'Bismillahi fi awwalihi wa akhirih', 'If you forgot Bismillah', 'إذا نسيت التسمية',
     'Say it when you remember, in the middle of your meal.', 'قُلها عندما تتذكر أثناء الأكل.'),
    ('bless_food', 'eating', 69, 1, 'اللَّهُمَّ بَارِكْ لَنَا فِيهِ وَأَطْعِمْنَا خَيْراً مِنْهُ', 'O Allah, bless it for us and feed us better than it.',
     'Allahumma barik lana fihi wa at\'imna khayran minh', 'Bless our food', 'بركة الطعام',
     'Say it when Allah gives you food.', 'قُلها عندما يرزقك الله الطعام.'),
    ('after_eating', 'eating', 70, 0, 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا، وَرَزَقَنِيهِ، مِنْ غَيْرِ حَوْلٍ مِنِّي وَلاَ قُوَّةٍ',
     'All praise is for Allah who fed me this and provided it for me without any might nor power from myself.',
     'Alhamdu lillahil-ladhi at\'amani hadha wa razaqanihi min ghayri hawlin minni wa la quwwah',
     'After eating', 'بعد الطعام', 'Say it when you finish your meal.', 'قُلها عندما تنتهي من الأكل.'),
    ('before_sleep', 'sleep', 28, 6, 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'In Your name O Allah, I live and die.',
     'Bismika Allahumma amutu wa ahya', 'Before sleeping', 'قبل النوم', 'Say it in bed before you fall asleep.', 'قُلها في فراشك قبل أن تنام.'),
    ('sleep_protect', 'sleep', 28, 5, 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
     'O Allah, protect me from Your punishment on the day Your servants are resurrected.',
     'Allahumma qini \'adhabaka yawma tab\'athu \'ibadak', 'Lying down to sleep', 'عند الاضطجاع للنوم',
     'Say it when you lie down to sleep.', 'قُلها عندما تستلقي للنوم.'),
    ('waking_up', 'sleep', 1, 0, 'الْحَمْدُ للَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا، وَإِلَيْهِ النُّشُورُ',
     'All praise is for Allah who gave us life after having taken it from us and unto Him is the resurrection.',
     'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilayhin-nushur', 'Waking up', 'عند الاستيقاظ',
     'Say it as soon as you wake up.', 'قُلها عندما تستيقظ من النوم.'),
    ('entering_home', 'home', 11, 0, 'بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
     'In the name of Allah we enter and in the name of Allah we leave, and upon our Lord we place our trust.',
     'Bismillahi walajna, wa bismillahi kharajna, wa \'ala Allahi rabbina tawakkalna', 'Entering the home', 'عند دخول البيت',
     'Say it when you come into your home, then say salam to your family.', 'قُلها عند دخول البيت، ثم سلِّم على أهلك.'),
    ('leaving_home', 'home', 10, 0, 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَاَ حَوْلَ وَلَا قُوَّةَ إِلاَّ بِاللَّهِ',
     'In the name of Allah, I place my trust in Allah, and there is no might nor power except with Allah.',
     'Bismillah, tawakkaltu \'ala Allah, wa la hawla wa la quwwata illa billah', 'Leaving the home', 'عند الخروج من البيت',
     'Say it when you go out of the door.', 'قُلها عندما تخرج من البيت.'),
    ('getting_dressed', 'home', 2, 0, 'الْحَمْدُ للَّهِ الَّذِي كَسَانِي هَذَا (الثَّوْبَ) وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلاَ قُوَّة',
     'All Praise is for Allah who has clothed me with this garment and provided it for me, with no power nor might from myself.',
     'Alhamdu lillahil-ladhi kasani hadha (ath-thawba) wa razaqanihi min ghayri hawlin minni wa la quwwah',
     'Getting dressed', 'عند لبس الثوب', 'Say it when you put on your clothes.', 'قُلها عندما تلبس ثيابك.'),
    ('entering_mosque', 'mosque', 13, 0, 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ', 'O Allah, open the gates of Your mercy for me.',
     'Allahummaf-tah li abwaba rahmatik', 'Entering the mosque', 'عند دخول المسجد',
     'Step in with your right foot first and say it.', 'ادخل برجلك اليمنى وقُلها.'),
    ('leaving_mosque', 'mosque', 14, 0, 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِك', 'O Allah, I ask You from Your favour.',
     'Allahumma inni as\'aluka min fadlik', 'Leaving the mosque', 'عند الخروج من المسجد',
     'Step out with your left foot first and say it.', 'اخرج برجلك اليسرى وقُلها.'),
    ('entering_bathroom', 'bathroom', 6, 0, '[بِسْمِ اللَّهِ] اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبْثِ وَالْخَبائِث',
     '(In the name of Allah).  O Allah, I take refuge with you from all evil and evil-doers.',
     '(Bismillah) Allahumma inni a\'udhu bika minal-khubuthi wal-khaba\'ith', 'Entering the bathroom', 'عند دخول الخلاء',
     'Say it before you go into the bathroom.', 'قُلها قبل أن تدخل الخلاء.'),
    ('leaving_bathroom', 'bathroom', 7, 0, 'غُفْرَانَكَ', 'I ask You (Allah) for forgiveness.', 'Ghufranak',
     'Leaving the bathroom', 'عند الخروج من الخلاء', 'Say it when you come out of the bathroom.', 'قُلها عندما تخرج من الخلاء.'),
    ('before_wudu', 'bathroom', 8, 0, 'بِسْمِ اللَّهِ', 'In the name of Allah.', 'Bismillah',
     'Before wudu', 'قبل الوضوء', 'Say it before you start washing for wudu.', 'قُلها قبل أن تبدأ الوضوء.'),
    ('after_wudu', 'bathroom', 9, 0, 'أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّداً عَبْدُهُ وَرَسُولُهُ',
     'I bear witness that none has the right to be worshipped except Allah, alone without partner, and I bear witness that Muhammad is His slave and Messenger.',
     'Ash-hadu an la ilaha illallahu wahdahu la sharika lah, wa ash-hadu anna Muhammadan \'abduhu wa rasuluh',
     'After wudu', 'بعد الوضوء', 'Say it when you finish wudu.', 'قُلها عندما تنتهي من الوضوء.'),
    ('after_wudu_2', 'bathroom', 9, 1, 'اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
     'O Allah, make me of those who return to You often in repentance and make me of those who remain clean and pure.',
     'Allahummaj-\'alni minat-tawwabina waj-\'alni minal-mutatahhirin', 'After wudu (2)', 'بعد الوضوء (٢)',
     'You can also say this after wudu.', 'وتقول أيضًا بعد الوضوء.'),
    ('riding', 'travel', 95, 0, 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنقَلِبُونَ',
     'How perfect He is, the One Who has placed this (transport) at our service and we ourselves would not have been capable of that, and to our Lord is our final destiny.',
     'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun',
     'Riding in a car or bus', 'عند الركوب', 'Say it when you sit in a car, bus, train or plane.', 'قُلها عندما تركب السيارة أو الحافلة أو الطائرة.'),
    ('anger', 'feelings', 82, 0, 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ', 'I take refuge with Allah from the accursed devil.',
     'A\'udhu billahi minash-shaytanir-rajim', 'When you feel angry', 'عند الغضب',
     'Say it when you feel angry, and try to calm down.', 'قُلها عندما تغضب، وحاول أن تهدأ.'),
    ('frightened', 'feelings', 126, 0, 'لاَ إِلَهَ إِلاَّ اللَّهُ', 'None has the right to be worshipped except Allah.',
     'La ilaha illallah', 'When you feel scared', 'عند الخوف', 'Say it when something scares you.', 'قُلها عندما تشعر بالخوف.'),
    ('forgiveness', 'feelings', 129, 2, 'أَسْتَغْفِرُ اللَّهَ الْعَظيمَ الَّذِي لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ القَيّوُمُ وَأَتُوبُ إِلَيهِ',
     'I seek Allah’s forgiveness, besides whom, none has the right to be worshipped except He, The Ever Living, The Self-Subsisting and Supporter of all, and I turn to Him in repentance.',
     'Astaghfirullahal-\'azimal-ladhi la ilaha illa huwal-hayyul-qayyumu wa atubu ilayh', 'Saying sorry to Allah', 'الاستغفار',
     'Say it when you made a mistake and want Allah to forgive you.', 'قُلها عندما تخطئ وتريد أن يغفر الله لك.'),
    ('pleased', 'everyday', 27, 12, 'رَضِيتُ بِاللَّهِ رَبَّاً، وَبِالْإِسْلاَمِ دِيناً، وَبِمُحَمَّدٍ صلى الله عليه وسلم نَبِيّاً',
     'I am pleased with Allah as a Lord, and Islam as a religion and Muhammad  as a Prophet.',
     'Raditu billahi rabba, wa bil-islami dina, wa bi-Muhammadin (sallallahu \'alayhi wa sallam) nabiyya',
     'Morning and evening', 'في الصباح والمساء', 'Say it three times in the morning and in the evening.', 'قُلها ثلاث مرات في الصباح والمساء.'),
    ('sneezing', 'everyday', 77, 0, 'الْحَمْدُ لِلَّهِ', 'All praise if for Allah.', 'Alhamdulillah',
     'When you sneeze', 'عند العطاس', 'Say it after you sneeze.', 'قُلها بعد أن تعطس.'),
    ('sneeze_reply', 'everyday', 77, 0, 'يَرْحَمُكَ اللَّهُ', 'May Allah have mercy upon you.', 'Yarhamukallah',
     'When someone sneezes', 'إذا عطس غيرك', 'Say it when someone sneezes and says Alhamdulillah.', 'قُلها لمن عطس وقال: الحمد لله.'),
    ('sneeze_answer', 'everyday', 77, 0, 'يَهْدِيكُمُ اللَّهُ وَيُصْلِحُ بَالَكُمْ', 'May Allah guide you and rectify your condition.',
     'Yahdikumullahu wa yuslihu balakum', 'Answering after a sneeze', 'الرد بعد العطاس',
     'Say it back when someone says Yarhamukallah to you.', 'قُلها لمن قال لك: يرحمك الله.'),
    ('thanks', 'everyday', 87, 0, 'جَزَاكَ اللَّهُ خَيْراً', 'May Allah reward you with goodness.', 'Jazakallahu khayra',
     'Saying thank you', 'عند الشكر', 'Say it when someone is kind to you or helps you.', 'قُلها لمن أحسن إليك أو ساعدك.'),
    ('rain', 'everyday', 64, 0, 'اللَّهُمَّ صَيِّباً نَافِعاً', 'O Allah, may it be a beneficial rain cloud.', 'Allahumma sayyiban nafi\'a',
     'When it rains', 'عند نزول المطر', 'Say it when you see the rain falling.', 'قُلها عندما ترى المطر ينزل.'),
    ('breaking_fast', 'everyday', 68, 0, 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ العُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
     'The thirst has gone and the veins are quenched, and reward is confirmed, if Allah wills.',
     'Dhahabaz-zama\'u wabtallatil-\'uruqu wa thabatal-ajru in sha\' Allah', 'Breaking the fast', 'عند الإفطار',
     'Say it after you break your fast in Ramadan.', 'قُلها بعد أن تفطر في رمضان.'),
]

# (id, cat, surah, ayah, arabic substring, english substring, translit, title_en, title_ar, when_en, when_ar)
Q = [
    ('parents_mercy', 'family', 17, 24, 'رَّبِّ ٱرۡحَمۡهُمَا كَمَا رَبَّيَانِي صَغِيرٗا', 'My Lord, have mercy upon them as they brought me up [when I was] small',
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
for (i, cat, ch, n, a, e, tr, te, ta, we, wa) in H:
    A, E = ar[ch]['array'][n], en[ch]['array'][n]
    a, e = need(a, A['text'], i), need(e, E['text'], i)
    out.append(dict(id=i, cat=cat, arabic=a, english=e, translit=tr, title_en=te, title_ar=ta, when_en=we, when_ar=wa,
                    count=A['count'],
                    source=dict(type='hisn', title='Hisn al-Muslim', ref=f"{en[ch]['category']} ({ar[ch]['category']}), chapter {ch}, no. {A['id']}"),
                    source_text=dict(ar=A['text'].strip(), en=E['text'].strip()),
                    review=dict(status='draft', reviewer=None, date=None,
                                notes='Arabic/English copied from Hisn al-Muslim; title, when-to-say and transliteration are drafts.')))
for (i, cat, s, v, a, e, tr, te, ta, we, wa) in Q:
    verse = next(x for x in json.loads((QURAN / f'chapters/en/{s}.json').read_text())['verses'] if x['id'] == v)
    a, e = need(a, verse['text'], i), need(e, verse['translation'], i)
    out.append(dict(id=i, cat=cat, arabic=a, english=e, translit=tr, title_en=te, title_ar=ta, when_en=we, when_ar=wa, count=1,
                    quranic=True,
                    source=dict(type='quran', title='Quran', ref=f'{s}:{v}'),
                    source_text=dict(ar=verse['text'], en=verse['translation']),
                    review=dict(status='draft', reviewer=None, date=None,
                                notes='Quran text (Uthmani) and Saheeh International; title, when-to-say and transliteration are drafts.')))
assert len({d['id'] for d in out}) == len(out)
dest = pathlib.Path(__file__).resolve().parent.parent / 'assets/content/duas/duas.json'
old = previous_reviews(dest, 'duas', 'id')
for d in out:
    d['review'] = old.get(d['id'], d['review'])
dest.write_text(json.dumps(dict(
    _about='Generated by tool/build_duas.py. Do not edit Arabic/English by hand.',
    _sources=['Hisn al-Muslim by Sa\'id ibn Wahf al-Qahtani, text via github.com/yousefasalya/islamic-pro-azkar-api (MIT)',
              'Quran: Uthmani text (King Fahd Complex via QuranEnc) and Saheeh International translation, via npm quran-json 3.1.2 (licence file: CC BY-SA 4.0)'],
    categories=[dict(id=c, en=e, ar=a) for c, e, a in CATS],
    duas=out), ensure_ascii=False, indent=1) + '\n')
print(len(out), 'duas ->', dest)
