import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Which bottom-nav tab a module lives under.
enum ModuleTab { learn, play, stories }

/// A learning module shown as a category card. All modules are free; [available] only
/// says whether its content has been built and reviewed yet.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.tab,
    required this.color,
    required this.glyph,
    required this.label,
    this.available = false,
  });
  final String id;
  final ModuleTab tab;
  final Color color;
  final Widget glyph;
  final String Function(AppLocalizations) label;
  final bool available;

  String get route => switch (tab) {
        ModuleTab.learn => '/learn/$id',
        ModuleTab.play => '/play/$id',
        ModuleTab.stories => '/stories',
      };
}

final List<LearningModule> kModules = [
  LearningModule(
      id: 'islam', tab: ModuleTab.learn, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.mosque_rounded), label: (l) => l.catLearnIslam, available: true),
  LearningModule(
      id: 'quran', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.menu_book_rounded), label: (l) => l.catQuran, available: true),
  LearningModule(
      id: 'arabic', tab: ModuleTab.learn, color: MkaColors.peach,
      glyph: const TileGlyph.text('أ ب'), label: (l) => l.catArabic, available: true),
  LearningModule(
      id: 'duas', tab: ModuleTab.learn, color: MkaColors.lavender,
      glyph: const TileGlyph.icon(Icons.volunteer_activism_rounded), label: (l) => l.catDuas, available: true),
  LearningModule(
      id: 'salah', tab: ModuleTab.learn, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.wb_twilight_rounded), label: (l) => l.catSalah, available: true),
  LearningModule(
      id: 'wudu', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.water_drop_rounded), label: (l) => l.catWudu, available: true),
  LearningModule(
      id: 'stories', tab: ModuleTab.stories, color: MkaColors.peach,
      glyph: const TileGlyph.icon(Icons.auto_stories_rounded), label: (l) => l.catStories, available: true),
  LearningModule(
      id: 'quiz', tab: ModuleTab.play, color: MkaColors.lavender,
      glyph: const TileGlyph.icon(Icons.quiz_rounded), label: (l) => l.catQuiz, available: true),
  LearningModule(
      id: 'games', tab: ModuleTab.play, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.extension_rounded), label: (l) => l.catGames, available: true),
  LearningModule(
      id: 'ramadan', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.nightlight_round), label: (l) => l.catRamadan, available: true),
  LearningModule(
      id: 'manners', tab: ModuleTab.learn, color: MkaColors.peach,
      glyph: const TileGlyph.icon(Icons.favorite_rounded), label: (l) => l.catManners, available: true),
  LearningModule(
      id: 'names', tab: ModuleTab.learn, color: MkaColors.lavender,
      glyph: const TileGlyph.text('٩٩'), label: (l) => l.catNames, available: true),
];

LearningModule? moduleById(String id) {
  for (final m in kModules) {
    if (m.id == id) return m;
  }
  return null;
}

/// Same suggestion for the whole day, rotating through modules.
LearningModule dailyModule(DateTime day) {
  final dayIndex = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return kModules[dayIndex % kModules.length];
}

/// Where "Continue learning" should take the child for a saved progress row.
String continueRoute(String contentType, String contentId) => switch (contentType) {
      'letter' => '/learn/arabic/letter/$contentId',
      'dua' => '/learn/duas/$contentId',
      'surah' => '/learn/quran/$contentId',
      'name' => '/learn/names/$contentId',
      // Lesson ids are unique; the lesson screen finds its own module.
      'lesson' => '/learn/lessons/lesson/$contentId',
      _ => moduleById(contentType)?.route ?? '/learn',
    };
