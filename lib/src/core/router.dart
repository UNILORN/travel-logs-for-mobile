import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai/presentation/ai_plan_composer_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/splash_page.dart';
import '../features/auth/providers.dart';
import '../features/itineraries/presentation/itinerary_editor_page.dart';
import '../features/itineraries/presentation/itinerary_list_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges()),
    redirect: (context, state) {
      final isSignedIn = authRepository.currentUser != null;
      final isOnSignIn = state.matchedLocation == '/sign-in';

      if (!isSignedIn && !isOnSignIn) {
        return '/sign-in';
      }

      if (isSignedIn &&
          (state.matchedLocation == '/' || state.matchedLocation == '/sign-in')) {
        return '/itineraries';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/itineraries',
        builder: (context, state) => const ItineraryListPage(),
      ),
      GoRoute(
        path: '/itineraries/new',
        builder: (context, state) => const ItineraryEditorPage(),
      ),
      GoRoute(
        path: '/itineraries/:id',
        builder: (context, state) {
          return ItineraryEditorPage(itineraryId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/ai/plan',
        builder: (context, state) => const AiPlanComposerPage(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<Object?> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
