# Muslim Kids Academy — Analysis, Architecture & Phased Plan

Status: living document. Last updated 2026-11-27.

## 1. Requirements analysis

**Product**: free-forever, ad-free, offline-first Islamic learning app for ages 4–12 on Android and iOS (phones and tablets). Charitable (Sadaqah Jariyah).

**Hard constraints** (non-negotiable, enforced in code review and release checklist):

| Constraint | How it's enforced |
|---|---|
| No ads, IAP, subscriptions, locked content | No ad/billing SDKs in `pubspec.yaml`; no `isPremium`/lock field in any content model |
| No login, no unnecessary PII | Profile holds only nickname (optional), avatar id, age group. No email, photo, birth date |
| No tracking/analytics | No analytics/crash SDKs. Release test asserts no network permission use at runtime (Android `INTERNET` permission removed from release manifest) |
| Fully offline | All content, fonts, images, audio bundled as assets. Fonts are bundled (no `google_fonts` runtime fetch) |
| Religious accuracy | Every religious content item carries `sources[]` and `review.status`. Release build filters out anything not `approved` |
| No depiction of Allah or prophets | Illustration guidelines (§7) + review checklist item |
| External links only behind parental gate | Single `ExternalLinkService` that requires gate pass |

**Biggest risks**

1. **Authentic content volume** — 30+ duas, 200+ quiz questions, 10 surahs, 99 names, stories. I must not author religious text from memory. Quran text will be imported from a verified source (Tanzil Uthmani, CC BY 3.0 terms) with checksum; duas/hadith only with explicit book+number references, all marked `draft` until a qualified scholar approves.
2. **Licensed audio** — recitations need explicit licence (e.g. EveryAyah recitations have varied permissions; must be confirmed per reciter). Dua/letter pronunciation audio likely needs to be commissioned. Until then audio features are built but ship with what's licensed.
3. **Illustrations** — no licensed illustration set exists yet. Phase 1 uses original vector art drawn in code (`CustomPainter`: mascot, crescent, stars, lantern, mosque, geometric pattern) so nothing unlicensed ships. A commissioned illustration set can replace these later.
4. **App size** — audio for 10 surahs × verse-by-verse + duas + letters. Budget: target < 120 MB install; Opus/AAC mono 48–64 kbps.

## 2. Architecture

Feature-first clean architecture, Riverpod for DI/state, GoRouter for navigation.

```
lib/
  main.dart                  # bootstrap: prefs, db, ProviderScope
  app.dart                   # MaterialApp.router, theme, locale, RTL
  core/
    router/                  # GoRouter config, route names, shell
    database/                # Drift database, tables, migrations
    settings/                # SharedPreferences-backed settings (locale, audio, motion, text scale)
    content/                 # content models + JSON loaders + review-status filter
    services/                # audio, external links (gated), notifications (later)
  design_system/
    tokens.dart              # colors, radii, spacing, durations
    theme.dart               # ThemeData (Nunito / Noto Naskh Arabic)
    illustrations/           # CustomPainter art: mascot, crescent, mosque, lantern, pattern
    widgets/                 # MkaCard, CategoryTile, PrimaryButton, StarBadge, ProgressRing…
  features/
    splash/ onboarding/ home/ learn/ quran/ arabic/ duas/ wudu/ salah/
    stories/ play/ quiz/ journey/ parents/ ramadan/ names_of_allah/ manners/
      each: data/ (repository) · domain/ (models) · presentation/ (screens, widgets, providers)
  l10n/                      # ARB files (en, ar) → generated AppLocalizations
assets/
  fonts/  content/<lang>/*.json  audio/  images/
test/  integration_test/
```

**Data layers**

- *Bundled content* (read-only): JSON under `assets/content/`, parsed into typed models, cached in memory by Riverpod providers.
- *User state* (read-write): Drift/SQLite — profiles, progress, favorites, bookmarks, quiz results, achievements. Versioned `schemaVersion` with migrations.
- *Settings*: SharedPreferences — onboarding done, locale override, audio on/off, sound effects, reduced motion, text scale, active profile id.

**Dependencies** (kept minimal): `flutter_riverpod`, `go_router`, `drift` + `drift_flutter`, `shared_preferences`, `intl`, `flutter_localizations`. Later phases: `just_audio` (audio), `flame` only if a game truly needs a game loop (most games are plain widgets), `flutter_local_notifications` (optional reminders), `lottie` only if commissioned animations arrive.

## 3. Screen inventory

| # | Screen | Phase |
|---|---|---|
| 1 | Splash | 1 |
| 2 | Onboarding ×4 (Welcome, Learn, Play, Grow) | 1 |
| 3 | Setup: age group, language, nickname, avatar, audio | 1 |
| 4 | Home dashboard | 1 |
| 5 | Learn hub (module list) | 1 shell / 2 content |
| 6 | Play hub (game list) | 1 shell / 3 content |
| 7 | Stories library | 1 shell / 3 content |
| 8 | My Journey | 1 shell / 3 content |
| 9 | Learn Islam: topic list → lesson player (intro, explanation, activity, quiz, summary, celebration) | 2 |
| 10 | Arabic: letter grid → letter lesson → tracing canvas → mini quiz; vocab categories | 2 |
| 11 | Duas: categories → dua list → dua detail (memorize mode) | 2 |
| 12 | Quran: surah list → surah player (verse highlight, repeat, speed) → revision | 2 |
| 13 | Wudu: step guide → sequence game → quiz → certificate | 2 |
| 14 | Salah: prayer overview → preparation → positions guide → recitations → sequencing | 2 |
| 15 | Quiz: category picker → quiz runner → results | 3 |
| 16 | Games ×10: intro/instructions → game → result | 3 |
| 17 | Story reader (pages, narration, bookmarks, reflection) | 3 |
| 18 | Achievements/badges, certificates | 3 |
| 19 | Ramadan & Eid hub + lessons + activity sheets | 4 |
| 20 | Names of Allah list → detail → revision | 4 |
| 21 | Good manners lessons | 4 |
| 22 | Parental gate | 1 (gate) / 4 (area) |
| 23 | Parents Area: profiles, reports, settings, sources & review info, privacy, about, reset, delete data, licenses | 4 |

## 4. Navigation flows

```
Splash ─┬─ (first launch) → Onboarding 1–4 → Setup → Home
        └─ (returning)    → Home
ShellRoute (bottom nav, state preserved per tab)
  /home        → /learn/<module>… (category cards deep-link into tabs)
  /learn       → /learn/islam, /learn/quran, /learn/arabic, /learn/duas, /learn/wudu, /learn/salah …
  /play        → /play/<gameId>
  /stories     → /stories/<storyId>
  /journey     → /journey/badges
/parents-gate  → /parents (full-screen, outside shell)
```

Back from any tab root returns to Home; Android back on Home exits. Parental gate is a full-screen route; failing it returns to the previous screen with no penalty.

## 5. Design system

- **Colors** (tokens.dart): emerald `#16866D`, forest `#124D40`, gold `#F5C451`, sky `#DCEEFF`, lavender `#E8DFF8`, peach `#FFE1CC`, mint `#DDF4E5`, cream `#FFF9EF`, text `#20352F`, white.
  Contrast: body text `#20352F` on cream ≈ 12:1; white on emerald ≈ 4.6:1 (AA for text ≥ 18px, used only on large labels/buttons); gold is decorative only, never text on light backgrounds.
- **Radii**: sm 16, md 20, lg 24, xl 28. **Spacing**: 4/8/12/16/24/32/48.
- **Typography**: Nunito (OFL) for Latin, Noto Naskh Arabic (OFL) for Arabic UI and letters. Quran text will use a dedicated Uthmani font (candidates: KFGQPC Uthmanic Script HAFS — licence to verify; Amiri Quran — OFL). Base body 18sp, min 16sp; respects system text scale plus in-app scale.
- **Touch targets**: ≥ 56×56 dp for kids (above the 48 dp guideline).
- **Motion**: 200–400 ms ease-out; all decorative animation disabled when reduced motion is on (app setting OR OS `disableAnimations`).
- **Illustration rules**: no faces/figures for prophets or companions; no depiction of Allah; mosques, lanterns, crescents, nature, animals and child characters (generic, modest) are fine. Mascot: "Noor" the kitten.
- **Components**: `MkaCard`, `CategoryTile`, `PrimaryButton`, `MkaChip`, `StarCounter`, `ProgressRing`, `GeometricPatternBackground`, `MascotNoor`, `MkaBottomNav`.

## 6. Educational content models

All religious items share a provenance block:

```json
"sources": [{"type": "quran|hadith|book|website", "title": "Sahih al-Bukhari", "ref": "6312", "url": null}],
"review": {"status": "draft|in_review|approved", "reviewer": null, "date": null, "notes": null}
```

| Model | Key fields |
|---|---|
| `Surah` | id, number, nameAr, nameTranslit, ayahs[{number, textAr, translation{lang:text}, audio}], explanation{lang}, source(text edition + checksum), review |
| `Dua` | id, category, textAr, transliteration, translation{lang}, explanation{lang}, whenToRecite{lang}, audio, sources[], review |
| `Lesson` | id, module, ageGroups[], title{lang}, intro, sections[], activity{type, data}, quizIds[], summary, sources[], review |
| `ArabicLetter` | id, order, letter, nameAr, nameTranslit, forms{isolated, initial, medial, final}, examples[{word, translit, meaning, image}], audio, strokeGuide |
| `QuizQuestion` | id, ageGroup, difficulty(1–3), category, type(mcq/trueFalse/image/audio/match/sequence), prompt{lang}, options[], correct, explanation{lang}, sources[], review |
| `Story` | id, category, isFictional (bool, required), title, pages[{text, image, audio}], reflectionQuestions[], lessons[], sources[], review |
| `NameOfAllah` | id, number, nameAr, translit, translation{lang}, explanation{lang}, reference(Quran verse), audio, review |
| `Game` | id, minAge, maxAge, difficulty levels, contentRefs |

User-state tables (Drift): `profiles`, `progress(profileId, contentType, contentId, status, stars, score, updatedAt)`, `favorites`, `bookmarks`, `quiz_attempts`, `achievements`.

**Release gate**: `ContentFilter` drops any item whose `review.status != approved` when `kReleaseMode`; debug builds show drafts with a visible "DRAFT" ribbon.

## 7. Assets & licensing

| Asset | Plan | Licence | Status |
|---|---|---|---|
| Nunito font | bundled | SIL OFL 1.1 | ✅ bundled |
| Noto Naskh Arabic | bundled | SIL OFL 1.1 | ✅ bundled |
| Quran Uthmani font | Amiri Quran (OFL) or KFGQPC (verify terms) | TBD | ⏳ |
| Quran text | Tanzil.net Uthmani text (verbatim, unmodified, with attribution and link to tanzil.net as their terms require) | Tanzil terms (CC BY 3.0, no modification) | ⏳ Phase 2 |
| Quran translation (EN) | Must be licensed for redistribution — e.g. Saheeh International requires permission; consider a public-domain translation or commissioned child-friendly explanation | TBD | ⏳ needs your decision |
| Recitation audio | Verse-by-verse from a reciter with explicit redistribution permission | TBD | ⏳ needs permission |
| Dua text & references | From Hisnul Muslim with hadith numbers; each verified against the hadith collection | n/a (text) — translation licence TBD | ⏳ needs scholar review |
| Dua/letter pronunciation audio | Commission a qualified reciter/teacher | Work-for-hire | ⏳ |
| Illustrations & mascot | Phase 1: original code-drawn vectors. Later: commissioned set | Own | ✅ Phase 1 art |
| UI sounds | Generate originally or CC0 | CC0 | ⏳ Phase 3 |

## 8. Phased implementation plan

| Phase | Scope | Exit criteria |
|---|---|---|
| **1 Foundation** | scaffold, design system, branding art, router + bottom nav, splash, onboarding + setup, home dashboard, Drift DB, settings, EN/AR localization with RTL, parental gate | `flutter analyze` clean; unit + widget tests pass for DB, settings, router, onboarding, home, RTL |
| **2 Core education** | content loader + review filter, Learn Islam, Arabic Alphabet (+ tracing canvas), Duas, Quran Academy, Wudu, Salah | content schema tests; each module navigable; draft content clearly marked |
| **3 Interactive** | quiz engine, 10 games, story reader, audio system (`just_audio`), achievements | engine/game logic unit tests; widget tests for each game |
| **4 Additional** | Ramadan & Eid, Names of Allah, Good manners, Parents Area, progress reports | gate tests; delete-all-data test |
| **5 Production** | scholar review, licensing review, a11y and performance pass, privacy review, store builds and metadata | release checklist complete |

**Content I will NOT produce without review**: any Arabic religious text other than verbatim imports from verified sources; hadith references I can't verify; rulings. These go in as `draft` with references to check, or are left as clearly listed gaps.
