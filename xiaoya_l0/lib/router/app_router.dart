import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/garden/garden_page.dart';
import '../features/home/today_home_page.dart';
import '../features/lesson/lesson_player_page.dart';
import '../features/parent/parent_gate_page.dart';
import '../features/parent/parent_plan_page.dart';
import '../features/parent/parent_reminders_page.dart';
import '../features/play/play_page.dart';
import '../features/shell/kid_shell.dart';
import '../features/videos/videos_page.dart';

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  const shotRoute = String.fromEnvironment('SHOT_ROUTE');
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: shotRoute.isEmpty ? '/today' : shotRoute,
    routes: [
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
                builder: (context, state) => TodayHomePage(
                  initialUnitId: state.uri.queryParameters['unit'],
                ),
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
          return LessonPlayerPage(
            lessonId: id,
            focusGame: focus == 'game',
            initialStep: step,
            initialWordIndex: word,
            autoClaim: claim,
          );
        },
      ),
      GoRoute(
        name: 'parentGate',
        path: '/parent/gate',
        parentNavigatorKey: _rootKey,
        builder: (_, state) {
          final redirect =
              state.uri.queryParameters['to'] ?? '/parent/plan';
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
