import '../features/mia/classroom.dart';
import '../features/write/writing.dart';
import '../features/videos/songs.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/adventures/adventures.dart';
import '../features/garden/garden_page.dart';
import '../features/home/today_home_page.dart';
import '../features/lesson/lesson_player_page.dart';
import '../features/parent/parent_gate_page.dart';
import '../features/parent/parent_plan_page.dart';
import '../features/parent/parent_reminders_page.dart';
import '../features/play/play_page.dart';
import '../features/play/quiz.dart';
import '../core/picture_book.dart';
import '../features/shell/kid_shell.dart';
import '../features/videos/videos_page.dart';
import '../features/videos/film_player.dart';
import '../features/videos/say_along.dart';

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  const shotRoute = String.fromEnvironment('SHOT_ROUTE');
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: shotRoute.isEmpty ? '/today' : shotRoute,
    routes: [
      GoRoute(
        path: '/mia/:id',
        builder: (_, s) => Classroom(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/write', builder: (_, state) => const WritingPage()),
      GoRoute(path: '/songs', builder: (_, state) => const SongsPage()),
      GoRoute(
        path: '/talk/:id',
        builder: (_, state) => SayAlongPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/quiz/:topic',
        builder: (_, s) {
          final index = int.tryParse(s.pathParameters['topic'] ?? '') ?? 0;
          return QuizPage(
            topic: topics[index.clamp(0, topics.length - 1)],
            first: s.uri.queryParameters['word'],
          );
        },
      ),
      GoRoute(
        path: '/watch/:id',
        builder: (_, state) => FilmPlayerPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/adventures',
        builder: (_, _) => const Adventures(),
        routes: [
          GoRoute(
            path: ':scene',
            builder: (_, state) => Adventures(
              scene: state.pathParameters['scene'],
              practice: state.uri.queryParameters['movie'] == '1',
            ),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return KidShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: 'today',
                path: '/today',
                builder: (_, _) => const TodayHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: 'play',
                path: '/play',
                builder: (context, _) => const PlayPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: 'garden',
                path: '/garden',
                builder: (context, _) => const GardenPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: 'videos',
                path: '/videos',
                builder: (context, _) => const VideosPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        name: 'lesson',
        path: '/lesson/:lessonId',
        parentNavigatorKey: _rootKey,
        builder: (context, state) {
          final id = state.pathParameters['lessonId']!;
          final focus = state.uri.queryParameters['focus'];
          final step = int.tryParse(state.uri.queryParameters['step'] ?? '');
          final word = int.tryParse(state.uri.queryParameters['word'] ?? '');
          final claim = state.uri.queryParameters['claim'] == '1';
          return Scaffold(
            body: LessonPlayerPage(
              lessonId: id,
              focusGame: focus == 'game',
              review: state.uri.queryParameters['review'] == '1',
              initialStep: step,
              initialWordIndex: word,
              autoClaim: claim,
            ),
          );
        },
      ),
      GoRoute(
        name: 'parentGate',
        path: '/parent/gate',
        parentNavigatorKey: _rootKey,
        builder: (_, state) {
          final redirect = state.uri.queryParameters['to'] ?? '/parent/plan';
          return ParentGatePage(redirectTo: redirect);
        },
      ),
      GoRoute(
        name: 'parentPlan',
        path: '/parent/plan',
        parentNavigatorKey: _rootKey,
        builder: (context, _) => const ParentPlanPage(),
      ),
      GoRoute(
        name: 'parentReminders',
        path: '/parent/reminders',
        parentNavigatorKey: _rootKey,
        builder: (context, _) => const ParentRemindersPage(),
      ),
      GoRoute(
        name: 'parentHome',
        path: '/parent',
        parentNavigatorKey: _rootKey,
        redirect: (context, state) => '/parent/plan',
      ),
    ],
  );
}
