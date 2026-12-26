# Content attribution & licences

| Asset | Source | Licence | Where used |
|---|---|---|---|
| Nunito font | Vernon Adams et al., github.com/google/fonts (ofl/nunito) | SIL Open Font License 1.1 (`assets/fonts/Nunito-OFL.txt`) | All Latin UI text |
| Noto Naskh Arabic font | The Noto Project Authors, github.com/google/fonts (ofl/notonaskharabic) | SIL Open Font License 1.1 (`assets/fonts/NotoNaskhArabic-OFL.txt`) | Arabic UI text, letter glyphs |
| Mascot (Noor the kitten), crescent, stars, geometric pattern, mosque, lantern, book | Original, drawn in code (`lib/design_system/illustrations/art.dart`) | Project's own | Throughout |
| Example-word pictures | Device emoji font (Apple Color Emoji / Noto Color Emoji), rendered by the OS, not bundled | OS-provided | Arabic letter lessons (interim) |
| Arabic letters data | Written for this project; letter names/forms are standard | Project's own (draft, pending educator review) | `assets/content/arabic/letters.json` |
| App icon & feature graphic illustration (boy holding the Quran) | Provided by the project owner, generated with ChatGPT image generation (`docs/brand/boy_source.png`) | Owner-provided; OpenAI terms assign output rights to the user | Launcher/store icon, Play feature graphic |
| Amiri Quran font | Khaled Hosny, github.com/google/fonts (ofl/amiriquran) | SIL Open Font License 1.1 (`assets/fonts/AmiriQuran-OFL.txt`) | Quran text, Quranic duas |
| Hisn al-Muslim text (Arabic, English, transliteration) | *Fortress of the Muslim*, Said bin Ali bin Wahf Al-Qahtani, English edition (Osoul, 2025). Source: IslamHouse.com, https://islamhouse.com/en/books/39062/ | Publisher's permission by email, 26 Dec 2026 (conditions below) | Duas, quotes in Salah/Wudu lessons (`tool/build_duas.py`, `tool/build_lessons.py`) |
| Dua audio (26 clips) | Hisn al-Muslim read by Sulayman al-Shuwayhi. Source: IslamHouse.com, https://islamhouse.com/ar/audios/2799103/ | Same permission. Cut per dua without re-encoding (`tool/cut_dua_audio.py`) | Duas |
| Saheeh International English, Uthmani Arabic | Noor International Center, version 1.1.2. Source: QuranEnc.com, https://quranenc.com/en/browse/english_saheeh | Same permission. It names the short surahs; the 4 Quranic duas and 10 lesson quotes use the same text | Quran Academy, Quranic duas, lesson quotes |
| Surah names and transliteration | npm `quran-json` 3.1.2 | Package licence file: CC BY-SA 4.0 (`assets/licenses/quran-json-CC-BY-SA-4.0.txt`) | Quran Academy |
| 99 Names of Allah (Arabic, transliteration, English meaning) | github.com/kabdeveloper/99-names-of-allah | **No licence stated**: get permission or replace the English meanings before production. Quran references are re-checked by `tool/build_names.py` | Names of Allah |
| Lessons and stories | Written for this project (`content_src/lessons.json`) | Project's own (draft, pending scholar review) | Learn Islam, Wudu, Salah, Ramadan & Eid, Good manners, Stories, Islamic Quiz, games |
| Material Icons | Google, bundled with Flutter | Apache 2.0 | UI icons |

## Conditions from IslamHouse.com / QuranEnc.com

- Text is shown exactly as published, and each dua is complete. Do not edit it by hand.
- The attribution line appears where the content appears.
- The content stays free for every user.
- Take the latest version for each release (check `SAHEEH_VERSION` in `tool/publishers.py` and the book page).
- Report any error in their content to them by email.
- This repository is public: never commit the complete book, translation or recordings, only what the app uses. These texts are not covered by the licence of the code.

Not included: Quran recitation (IslamHouse does not hold the rights; ask the publisher of the recitation) and Arabic letter pronunciation (they have none). Each will be added here with its exact licence before it ships.
