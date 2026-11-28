import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../arabic/arabic_screens.dart';
import '../hubs/module_screen.dart';
import 'lessons.dart';
import 'text_quiz.dart';

const kQuizRoundSize = 10;

/// Islamic Quiz: a round of random questions drawn from every lesson's quiz.
class IslamicQuizScreen extends ConsumerStatefulWidget {
  const IslamicQuizScreen({super.key});
  @override
  ConsumerState<IslamicQuizScreen> createState() => _IslamicQuizScreenState();
}

class _IslamicQuizScreenState extends ConsumerState<IslamicQuizScreen> {
  List<QuizItem>? _round;
  int _roundNo = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: MkaColors.lavender,
      appBar: moduleBar(context, l.catQuiz, fallback: '/play'),
      body: ref
          .watch(lessonsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => const Center(child: ComingSoonPanel()),
            data: (lessons) {
              final pool = [for (final les in lessons.where((x) => x.module != 'stories')) ...les.quiz];
              if (pool.isEmpty) return const Center(child: ComingSoonPanel());
              final round = _round ??= pickRandom(pool, kQuizRoundSize, ref.read(quizRandomProvider));
              return TextQuiz(
                key: ValueKey(_roundNo),
                questions: [for (final q in round) q.of(ar)],
                onFinished: (first, total, stars) async {
                  final p = ref.read(activeProfileIdProvider);
                  if (p == null) return;
                  await ref
                      .read(databaseProvider)
                      .recordProgress(
                        profileId: p,
                        contentType: 'quiz',
                        contentId: 'islamic',
                        status: ProgressStatus.completed,
                        stars: stars,
                        score: first,
                      );
                },
                resultActions: [
                  OutlinedButton(
                    key: const Key('newQuestions'),
                    onPressed: () => setState(() {
                      _round = null;
                      _roundNo++;
                    }),
                    child: Text(l.newQuestions),
                  ),
                  TextButton(onPressed: () => context.go('/play'), child: Text(l.backToPlay)),
                ],
              );
            },
          ),
    );
  }
}
