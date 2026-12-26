import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../content/provenance.dart';

/// Which bottom-nav tab a module lives under.
enum ModuleTab { learn, play, stories }

/// A learning module shown as a category card. All modules are free; [published] says whether
/// its content is approved, so the public can see it (test/core/modules_test.dart checks this).
class LearningModule {
  const LearningModule({
    required this.id,
    required this.tab,
    required this.color,
    required this.glyph,
    required this.label,
    this.published = false,
  });
  final String id;
  final ModuleTab tab;
  final Color color;
  final Widget glyph;
  final String Function(AppLocalizations) label;
  final bool published;

  /// Builds that show drafts have something to open in every module.
  bool get available => published || !kPublicBuild;

  String get route => switch (tab) {
        ModuleTab.learn => '/learn/$id',
        ModuleTab.play => '/play/$id',
        ModuleTab.stories => '/stories',
      };
}

final List<LearningModule> kModules = [
  LearningModule(
      id: 'islam', tab: ModuleTab.learn, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.mosque_rounded), label: (l) => l.catLearnIslam),
  LearningModule(
      id: 'quran', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.menu_book_rounded), label: (l) => l.catQuran, published: true),
  LearningModule(
      id: 'arabic', tab: ModuleTab.learn, color: MkaColors.peach,
      glyph: const TileGlyph.text('أ ب'), label: (l) => l.catArabic),
  LearningModule(
      id: 'duas', tab: ModuleTab.learn, color: MkaColors.lavender,
      glyph: const TileGlyph.icon(Icons.volunteer_activism_rounded), label: (l) => l.catDuas, published: true),
  LearningModule(
      id: 'salah', tab: ModuleTab.learn, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.wb_twilight_rounded), label: (l) => l.catSalah),
  LearningModule(
      id: 'wudu', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.water_drop_rounded), label: (l) => l.catWudu),
  LearningModule(
      id: 'stories', tab: ModuleTab.stories, color: MkaColors.peach,
      glyph: const TileGlyph.icon(Icons.auto_stories_rounded), label: (l) => l.catStories),
  LearningModule(
      id: 'quiz', tab: ModuleTab.play, color: MkaColors.lavender,
      glyph: const TileGlyph.icon(Icons.quiz_rounded), label: (l) => l.catQuiz),
  LearningModule(
      id: 'games', tab: ModuleTab.play, color: MkaColors.mint,
      glyph: const TileGlyph.icon(Icons.extension_rounded), label: (l) => l.catGames),
  LearningModule(
      id: 'ramadan', tab: ModuleTab.learn, color: MkaColors.sky,
      glyph: const TileGlyph.icon(Icons.nightlight_round), label: (l) => l.catRamadan),
  LearningModule(
      id: 'manners', tab: ModuleTab.learn, color: MkaColors.peach,
      glyph: const TileGlyph.icon(Icons.favorite_rounded), label: (l) => l.catManners),
  LearningModule(
      id: 'names', tab: ModuleTab.learn, color: MkaColors.lavender,
      glyph: const TileGlyph.text('٩٩'), label: (l) => l.catNames),
];

LearningModule? moduleById(String id) {
  for (final m in kModules) {
    if (m.id == id) return m;
  }
  return null;
}

/// Same suggestion for the whole day, rotating through the modules that have something to open.
LearningModule dailyModule(DateTime day) {
  final open = kModules.where((m) => m.available).toList();
  final dayIndex = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return open[dayIndex % open.length];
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
