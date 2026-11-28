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
| Hisn al-Muslim text (Arabic + English) | Sa'id ibn Wahf al-Qahtani; text via github.com/yousefasalya/islamic-pro-azkar-api | MIT for the repository (`assets/licenses/azkar-api-MIT.txt`). **Confirm** the English translation's own permission before production | Duas, quotes in Salah/Wudu lessons (`tool/build_duas.py`, `tool/build_lessons.py`) |
| Quran Arabic (Uthmani, King Fahd Complex via QuranEnc), Saheeh International English, transliteration | npm `quran-json` 3.1.2 | Package licence file: CC BY-SA 4.0 (`assets/licenses/quran-json-CC-BY-SA-4.0.txt`). **Confirm** Saheeh International redistribution permission (Dar Abul-Qasim) before production | Quran Academy, Quranic duas, lesson quotes |
| 99 Names of Allah (Arabic, transliteration, English meaning) | github.com/kabdeveloper/99-names-of-allah | **No licence stated**: get permission or replace the English meanings before production. Quran references are re-checked by `tool/build_names.py` | Names of Allah |
| Lessons and stories | Written for this project (`content_src/lessons.json`) | Project's own (draft, pending scholar review) | Learn Islam, Wudu, Salah, Ramadan & Eid, Good manners, Stories, Islamic Quiz, games |
| Material Icons | Google, bundled with Flutter | Apache 2.0 | UI icons |

Not included yet: recitation and dua audio (the Hisn al-Muslim dataset has MP3s, but their redistribution permission is unclear, so none are bundled), letter pronunciation audio. Each will be added here with its exact licence before it ships.
