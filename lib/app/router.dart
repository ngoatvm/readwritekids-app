import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/learner/application/learner_controller.dart';
import '../features/lessons/application/lesson_progress.dart';
import '../features/lessons/data/lessons.dart';
import '../features/lessons/data/play_game.dart';
import '../features/lessons/presentation/lesson_player_screen.dart';
import '../features/onboarding/application/onboarding_providers.dart';
import '../features/onboarding/presentation/child_setup_screen.dart';
import '../features/onboarding/presentation/consent_screen.dart';
import '../features/onboarding/presentation/placement_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/parent/presentation/parent_dashboard_screen.dart';
import 'session_redirect.dart';

/// Bridges Riverpod state to a Listenable so GoRouter re-evaluates its redirect when something
/// the redirect depends on changes. It must NOT fire on every learner change: saving a lesson
/// would rebuild the open lesson screen from step one.
class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh(Ref ref) {
    ref.listen(authControllerProvider.select((s) => s.status), (_, __) => notifyListeners());
    ref.listen(addingChildProvider, (_, __) => notifyListeners());
    ref.listen(
      learnerControllerProvider.select((s) => (s.status, s.onboarded, s.consent != null)),
      (_, __) => notifyListeners(),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionRefresh(ref);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => sessionRedirect(
      auth: ref.read(authControllerProvider),
      learner: ref.read(learnerControllerProvider),
      location: state.matchedLocation,
      hasChildDraft: ref.read(childDraftProvider) != null,
      addingChild: ref.read(addingChildProvider),
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/reauth', builder: (_, __) => const LoginScreen(reauth: true)),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/consent', builder: (_, __) => const ConsentScreen()),
      GoRoute(path: '/child-setup', builder: (_, __) => const ChildSetupScreen()),
      GoRoute(path: '/placement', builder: (_, __) => const PlacementScreen()),
      GoRoute(path: '/', builder: (_, __) => const HomeShell()),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (_, state) => _LessonRoute(lessonId: state.pathParameters['lessonId']),
      ),
      GoRoute(path: '/grown-ups', builder: (_, __) => const ParentDashboardScreen()),
    ],
  );
});

/// `/lesson/:lessonId`. Unknown or still-locked lessons go back Home.
class _LessonRoute extends ConsumerWidget {
  final String? lessonId;
  const _LessonRoute({required this.lessonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read once: watching would rebuild the lesson from step one when a result is saved.
    final skills = ref.read(learnerControllerProvider).skills;
    final progress = lessonProgress(skillViews(skills));
    final Lesson? lesson;
    if (lessonId == playGameId) {
      lesson = playGameFor(progress);
    } else {
      final entry = progress.where((p) => p.lesson.id == lessonId).firstOrNull;
      lesson = entry == null || entry.status == LessonStatus.locked ? null : entry.lesson;
    }
    if (lesson == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/');
      });
      return const Scaffold(body: SizedBox.shrink());
    }
    return LessonPlayerScreen(key: ValueKey(lesson.id), lesson: lesson);
  }
}
