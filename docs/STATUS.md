# Development status

## Phase 1 — Foundation ✅ (2026-11-27)

| Item | State | Verified by |
|---|---|---|
| Architecture (feature-first, Riverpod, GoRouter, Drift, SharedPreferences) | Done | `flutter analyze` clean |
| Design system: tokens, theme, cards, tiles, star pill, avatar | Done | screenshots in `docs/screenshots/` |
| Branding art: Noor the kitten (6 palettes), crescent, 8-point star, geometric pattern, mosque, lantern, book (all original, code-drawn) | Done | screenshots |
| Fonts bundled offline (Nunito, Noto Naskh Arabic, OFL) and shown in licences page | Done | screenshot tests load them |
| Splash (animated, ~1.7 s, 0.4 s with reduced motion) | Done | `app_flow_test` |
| Onboarding ×4 + setup (age group, language, nickname, avatar, audio prefs) | Done | `app_flow_test` |
| Home dashboard (greeting, avatar, mascot, continue, daily activity, featured story, progress, 12 categories) | Done | `app_flow_test`, layout tests |
| Bottom nav (5 tabs, state kept per tab, Android back → Home) | Done | `app_flow_test` |
| Learn / Play / Stories / My Journey tab roots | Shell only | content arrives in Phases 2–3 |
| Local DB: profiles, progress (best stars kept), favorites, delete-all | Done | `database_test` |
| Settings persistence (language override, narration, SFX, reduced motion, text size) | Done | `settings_test` |
| EN + AR localisation, RTL, device-language detection with fallback | Done | `rtl_layout_test`, `policy_test` |
| Parental gate (multiplication) + Parents Area basics (settings, about, licences, delete all data) | Done | `app_flow_test` |
| Responsive layouts 320 px phone → 1366 px tablet, EN + AR, no overflow | Done | `rtl_layout_test` (16 combos) |
| Accessibility: tap targets, labels (EN+AR), contrast (EN) | Done | `accessibility_test` |
| Offline / privacy guards: no INTERNET permission in release, no banned SDKs | Done | `policy_test` |

**Tests:** 46 passing (+1 opt-in screenshot suite) (`flutter test`), analyzer clean.

### Not verified yet
- Not run on a physical device or emulator (no Android SDK / Xcode in the build environment). Needs a run on a real phone and tablet.
- Arabic text contrast is checked by colour only; pixel-sampled contrast check is skipped for Arabic in tests.
- Category tiles show "Coming soon" until each module's reviewed content exists. They are not locked or paid; they're just not built yet. This label must be gone from every module before production (Phase 5 gate).

## Phase 2 — Core education (in progress)

### Done (2026-11-27)
| Item | Verified by |
|---|---|
| Content provenance model (`SourceRef`, `Review`, `ReviewStatus`) and `publishable()` release filter: release builds only show `approved` items, debug builds show a DRAFT ribbon | `arabic_logic_test` |
| Arabic Alphabet: 28 letters in JSON (`assets/content/arabic/letters.json`), RTL letter grid with per-letter stars | `arabic_logic_test`, `arabic_flow_test` |
| Letter lesson: big letter, Arabic + transliterated name, 4 positional forms (font shaping via zero-width joiner, non-joining letters handled), example word with picture | `arabic_flow_test`, screenshots |
| Finger-tracing canvas: faint guide, reset/retry, scoring by coverage of the glyph and ink outside it, stars saved | `arabic_logic_test` (scorer), `arabic_flow_test` |
| Letter mini quiz: 5 questions (find the letter, which letter, which word starts with), gentle "Try again!", first-try score, stars, progress saved | `arabic_logic_test`, `arabic_flow_test` |
| "Continue learning" resumes the last letter in progress; completed items are never downgraded | `database_test`, `arabic_flow_test` |

**Tests:** 66 passing, analyzer clean.

### Known limits
- All 28 letters are `draft`: example words/transliterations need an Arabic teacher's review. Until approved, **release builds show the Arabic module as "being prepared"** (by design).
- Example-word pictures are device emoji (no licence needed, but they look different per platform). Replace with commissioned illustrations later.
- No pronunciation audio yet, so the "listen and choose" exercise and audio narration are not built.
- Tracing checks shape coverage, not stroke order (no reliable stroke-order data source yet).

### Remaining in Phase 2
Arabic vocabulary categories (numbers, colours, animals…), Learn Islam lesson player, Daily Duas, Quran Academy, Wudu, Salah. These need the inputs below.

### Inputs needed from the project owner
1. Quran translation licence (which English translation may be redistributed).
2. Recitation audio with redistribution permission (reciter + source).
3. A qualified scholar/teacher to review duas, lessons, Wudu and Salah content.
4. Pronunciation audio for letters and duas (commission or licensed source).

## Every section functional for scholar review (2026-11-28)

All 12 modules now open real content. Everything is `draft` until the reviewer approves it, so it shows only in builds made with `--dart-define=SHOW_DRAFTS=true` (internal testing) and in debug builds, with a DRAFT ribbon.

| Module | Content | Verified by |
|---|---|---|
| Daily Duas | 32 duas in 9 situations (eating, sleep, home, mosque, bathroom & wudu, travel, feelings, every day, parents & knowledge). Arabic and English are exact excerpts of Hisn al-Muslim or the Quran (build fails otherwise); full source passage shown for reviewers. Favourites, hide-the-words practice, 3 stars when learned | `duas_test`, `duas_flow_test`, screenshots |
| Quran Academy | 10 short surahs (1, 103, 106–110, 112–114), Uthmani script in Amiri Quran font, meaning and transliteration toggles, memorise mode (tap to reveal each verse), favourites, completion | `quran_test`, `quran_flow_test`, screenshots |
| Names of Allah | 99 names, grid and detail, learned marks; Quran references kept only if the name is really in that verse (190 kept, 43 dropped) | `names_flow_test`, screenshots |
| Learn Islam, Wudu, Salah, Ramadan & Eid, Good manners | 17 picture-page lessons (EN + AR) with 3-question quizzes; step numbering for wudu and salah; quotes copied from Quran / Hisn al-Muslim | `lessons_flow_test` |
| Islamic Quiz | 10 random questions per round from 51 lesson questions | `lessons_flow_test` |
| Games | Letter memory, wudu in order, salah in order | `games_flow_test` |
| Stories | 4 made-up moral stories, labelled as made-up, no prophets or real people | `lessons_flow_test` |

Reviewer spreadsheet: `review/content_review.xlsx` (one tab per section, 190 rows). `python3 tool/review_pack.py import <file>` writes the decisions back; content builders keep those decisions when re-run.

**Tests:** 87 passing (+ opt-in screenshot suites), analyzer clean.

### Still not done
- No audio anywhere (no licensed recitation or pronunciation audio yet).
- Not run on a real device by us; the owner's internal-test install is the first device run.
- Licences to confirm before production: Saheeh International translation, Hisn al-Muslim English text, 99 Names dataset (see `CONTENT_ATTRIBUTION.md`).

## IslamHouse.com / QuranEnc.com content (2026-12-26)

- 28 duas now use the text of the IslamHouse English Hisn al-Muslim (each complete, with its transliteration); mosque and riding duas are longer than before.
- 10 surahs, 4 Quranic duas and lesson quotes use Saheeh International 1.1.2 from QuranEnc.com, with its footnotes.
- 26 duas have a Listen button (Sulayman al-Shuwayhi). *Forgiveness* and *When you sneeze* have none: the reader joins them to the words before.
- Clip boundaries were checked by speech recognition, not by a person listening. Playback has not been tried on a phone.
- Everything is still `draft`: permission to use the text is not a review of the app.

## Public version with Duas and Quran only (2026-12-26)
- The app owner approved the 32 duas and 10 surahs for release, including our titles, hints and transliteration. This is the owner's approval, **not a scholar's review**; each item's `review` field says so.
- All other sections stay draft and show "Coming soon" to the public. Internal-test builds (`SHOW_DRAFTS`) still open everything.
- To see the public version: `test/screenshots/public_version_test.dart` (`PUBLIC_PREVIEW`).
- To open another section: approve its items, then set `published: true` in `lib/core/catalog/modules.dart` (a test checks the two match).
