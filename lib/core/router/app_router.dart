import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/arabic/arabic_screens.dart';
import '../../features/duas/duas_screens.dart';
import '../../features/quran/quran_screens.dart';
import '../../features/names/names_screens.dart';
import '../../features/games/games_screens.dart';
import '../../features/lessons/islamic_quiz_screen.dart';
import '../../features/lessons/lesson_screens.dart';
import '../../features/home/home_screen.dart';
import '../../features/hubs/hub_screens.dart';
import '../../features/hubs/module_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/setup_screen.dart';
import '../../features/parents/parental_gate.dart';
import '../../features/parents/parents_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../settings/app_settings.dart';

abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const setup = '/setup';
  static const home = '/home';
  static const learn = '/learn';
  static const play = '/play';
  static const stories = '/stories';
  static const journey = '/journey';
  static const parentsGate = '/parents-gate';
  static const parents = '/parents';
}

const _preOnboarding = {Routes.splash, Routes.onboarding, Routes.setup};

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final done = ref.read(settingsProvider).onboardingDone;
      final loc = state.matchedLocation;
      if (!done && !_preOnboarding.contains(loc)) return Routes.onboarding;
      if (done && (loc == Routes.onboarding || loc == Routes.setup)) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.setup, builder: (_, _) => const SetupScreen()),
      GoRoute(path: Routes.parentsGate, builder: (_, _) => const ParentalGateScreen()),
      GoRoute(path: Routes.parents, builder: (_, _) => const ParentsScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.learn,
              builder: (_, _) => const LearnHubScreen(),
              routes: [
                GoRoute(
                  path: 'arabic',
                  builder: (_, _) => const LettersScreen(),
                  routes: [
                    GoRoute(
                      path: 'letter/:id',
                      builder: (_, s) => LetterLessonScreen(letterId: s.pathParameters['id']!),
                      routes: [
                        GoRoute(
                            path: 'trace',
                            builder: (_, s) => TraceScreen(letterId: s.pathParameters['id']!)),
                        GoRoute(
                            path: 'quiz',
                            builder: (_, s) => LetterQuizScreen(letterId: s.pathParameters['id']!)),
                      ],
                    ),
                  ],
                ),
                GoRoute(
                  path: 'quran',
                  builder: (_, _) => const QuranScreen(),
                  routes: [
                    GoRoute(
                        path: ':n',
                        builder: (_, s) => SurahScreen(number: int.tryParse(s.pathParameters['n']!) ?? 0)),
                  ],
                ),
                GoRoute(
                  path: 'names',
                  builder: (_, _) => const NamesScreen(),
                  routes: [
                    GoRoute(
                        path: ':n',
                        builder: (_, s) => NameDetailScreen(number: int.tryParse(s.pathParameters['n']!) ?? 0)),
                  ],
                ),
                GoRoute(
                  path: 'duas',
                  builder: (_, _) => const DuasScreen(),
                  routes: [
                    GoRoute(path: ':id', builder: (_, s) => DuaDetailScreen(duaId: s.pathParameters['id']!)),
                  ],
                ),
                GoRoute(
                  path: ':moduleId',
                  builder: (_, s) => ModuleScreen(moduleId: s.pathParameters['moduleId']!),
                  routes: [
                    GoRoute(
                        path: 'lesson/:id',
                        builder: (_, s) =>
                            LessonScreen(moduleId: s.pathParameters['moduleId']!, lessonId: s.pathParameters['id']!)),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.play,
              builder: (_, _) => const PlayHubScreen(),
              routes: [
                GoRoute(path: 'quiz', builder: (_, _) => const IslamicQuizScreen()),
                GoRoute(
                  path: 'games',
                  builder: (_, _) => const GamesScreen(),
                  routes: [
                    GoRoute(path: 'memory', builder: (_, _) => const MemoryGameScreen()),
                    GoRoute(
                        path: 'wudu-order',
                        builder: (_, _) => const OrderGameScreen(gameId: 'wudu-order', lessonId: 'wudu_steps')),
                    GoRoute(
                        path: 'salah-order',
                        builder: (_, _) => const OrderGameScreen(gameId: 'salah-order', lessonId: 'how_to_pray')),
                  ],
                ),
                GoRoute(
                    path: ':moduleId',
                    builder: (_, s) => ModuleScreen(moduleId: s.pathParameters['moduleId']!)),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.stories,
              builder: (_, _) => const StoriesHubScreen(),
              routes: [
                GoRoute(
                    path: ':id',
                    builder: (_, s) => LessonScreen(moduleId: 'stories', lessonId: s.pathParameters['id']!)),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.journey, builder: (_, _) => const JourneyScreen()),
          ]),
        ],
      ),
    ],
    errorBuilder: (_, _) => const HomeScreen(),
  );
});

/// True when animations should be skipped (app setting or OS accessibility setting).
bool reduceMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);
