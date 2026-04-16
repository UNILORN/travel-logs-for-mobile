import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai/presentation/ai_plan_composer_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/splash_page.dart';
import '../features/auth/providers.dart';
import '../features/bookshelf/presentation/bookshelf_page.dart';
import '../features/bookshelf/presentation/trip_record_list_page.dart';
import '../features/bookshelf/presentation/trip_record_detail_page.dart';
import '../features/itineraries/presentation/itinerary_editor_page.dart';
import '../features/itineraries/presentation/itinerary_list_page.dart';
import '../features/navigation/presentation/navigation_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/source_trips/presentation/source_trip_detail_page.dart';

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
          (state.matchedLocation == '/' ||
              state.matchedLocation == '/sign-in')) {
        return '/itineraries';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/bookshelf',
        builder: (context, state) => const BookshelfPage(),
      ),
      GoRoute(
        path: '/bookshelf/:id',
        builder: (context, state) {
          return TripRecordDetailPage(recordId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/records',
        builder: (context, state) => const TripRecordListPage(),
      ),
      GoRoute(
        path: '/source-trips/:id',
        builder: (context, state) {
          return SourceTripDetailPage(tripId: state.pathParameters['id']!);
        },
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
        path: '/navigate',
        builder: (context, state) => const NavigationPage(),
      ),
      GoRoute(
        path: '/ai/plan',
        builder: (context, state) => const AiPlanComposerPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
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
