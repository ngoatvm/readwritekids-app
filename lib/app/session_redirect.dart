import '../features/auth/application/auth_controller.dart';
import '../features/learner/data/learner_models.dart';

const signedOutRoutes = {'/welcome', '/login', '/register'};
const setupRoutes = {'/consent', '/child-setup', '/placement'};

/// Decides where the app should be for the current session. Returns null to stay put.
///
/// - While saved data and the session load: splash.
/// - Set up on this device (consent and child): the child can always learn, signed in or not,
///   so sign-in and setup screens are skipped.
/// - Not set up and signed out: only the welcome, login and register screens.
/// - Not set up and signed in: consent, then child profile, then placement.
String? sessionRedirect({
  required AuthState auth,
  required LearnerState learner,
  required String location,
  required bool hasChildDraft,
  bool addingChild = false,
}) {
  if (auth.status == AuthStatus.unknown || learner.status == LearnerStatus.unknown) {
    return location == '/splash' ? null : '/splash';
  }

  // Anyone can ask for a reset link, signed in or not.
  if (location == '/forgot-password') return null;

  if (learner.onboarded) {
    // A grown-up adding another child may use the child setup screens.
    if (addingChild && auth.status == AuthStatus.authenticated && (location == '/child-setup' || location == '/placement')) {
      return location == '/placement' && !hasChildDraft ? '/child-setup' : null;
    }
    final leave = location == '/splash' || signedOutRoutes.contains(location) || setupRoutes.contains(location);
    return leave ? '/' : null;
  }

  if (auth.status == AuthStatus.unauthenticated) {
    return signedOutRoutes.contains(location) ? null : '/welcome';
  }

  if (!setupRoutes.contains(location)) return learner.consent != null ? '/child-setup' : '/consent';
  if (location == '/consent' && learner.consent != null) return '/child-setup';
  if (location == '/placement' && !hasChildDraft) return '/child-setup';
  return null;
}
