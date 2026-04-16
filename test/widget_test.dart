import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travel_logs_for_mobile/src/app/travel_logs_app.dart';
import 'package:travel_logs_for_mobile/src/core/localization/app_localizations.dart';
import 'package:travel_logs_for_mobile/src/core/localization/locale_controller.dart';
import 'package:travel_logs_for_mobile/src/features/ai/domain/ai_trip_planner.dart';
import 'package:travel_logs_for_mobile/src/features/ai/providers.dart';
import 'package:travel_logs_for_mobile/src/features/auth/domain/app_user.dart';
import 'package:travel_logs_for_mobile/src/features/auth/domain/auth_repository.dart';
import 'package:travel_logs_for_mobile/src/features/auth/providers.dart';
import 'package:travel_logs_for_mobile/src/features/itineraries/domain/itinerary_models.dart';
import 'package:travel_logs_for_mobile/src/features/itineraries/domain/itinerary_repository.dart';
import 'package:travel_logs_for_mobile/src/features/itineraries/providers.dart';

void main() {
  final ja = AppLocalizations(const Locale('ja'));

  testWidgets('unauthenticated users land on sign-in', (tester) async {
    final authRepository = FakeAuthRepository();
    final itineraryRepository = FakeItineraryRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLocaleProvider.overrideWith(FakeAppLocaleController.new),
          authRepositoryProvider.overrideWithValue(authRepository),
          itineraryRepositoryProvider.overrideWithValue(itineraryRepository),
          aiTripPlannerProvider.overrideWithValue(FakeAiTripPlanner()),
        ],
        child: const TravelLogsApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(ja.signInWithGoogle), findsOneWidget);
  });

  testWidgets('authenticated users see itinerary list', (tester) async {
    final authRepository = FakeAuthRepository(
      initialUser: const AppUser(
        uid: 'user-1',
        email: 'traveler@example.com',
        displayName: 'Traveler',
      ),
    );
    final itineraryRepository = FakeItineraryRepository(
      items: [
        Itinerary(
          id: 'trip-1',
          title: 'Kyoto weekend',
          destination: 'Kyoto',
          startDate: DateTime(2026, 4, 20),
          endDate: DateTime(2026, 4, 22),
          ownerUid: 'user-1',
          memberIds: const ['user-1'],
          memberRoles: const {'user-1': 'owner'},
          createdAt: DateTime(2026, 4, 1),
          updatedAt: DateTime(2026, 4, 2),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLocaleProvider.overrideWith(FakeAppLocaleController.new),
          authRepositoryProvider.overrideWithValue(authRepository),
          itineraryRepositoryProvider.overrideWithValue(itineraryRepository),
          aiTripPlannerProvider.overrideWithValue(FakeAiTripPlanner()),
        ],
        child: const TravelLogsApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(ja.tripsTitle),
      ),
      findsOneWidget,
    );
    expect(find.text('Kyoto weekend'), findsOneWidget);
  });

  testWidgets('main and itinerary detail tabs stay separate', (tester) async {
    final authRepository = FakeAuthRepository(
      initialUser: const AppUser(
        uid: 'user-1',
        email: 'traveler@example.com',
        displayName: '旅人',
      ),
    );
    final itineraryRepository = FakeItineraryRepository(
      items: [
        Itinerary(
          id: 'trip-1',
          title: '京都週末旅',
          destination: '京都',
          startDate: DateTime(2026, 4, 20),
          endDate: DateTime(2026, 4, 22),
          ownerUid: 'user-1',
          memberIds: const ['user-1'],
          memberRoles: const {'user-1': 'owner'},
          createdAt: DateTime(2026, 4, 1),
          updatedAt: DateTime(2026, 4, 2),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLocaleProvider.overrideWith(FakeAppLocaleController.new),
          authRepositoryProvider.overrideWithValue(authRepository),
          itineraryRepositoryProvider.overrideWithValue(itineraryRepository),
          aiTripPlannerProvider.overrideWithValue(FakeAiTripPlanner()),
        ],
        child: const TravelLogsApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byTooltip('旅程'), findsOneWidget);
    expect(find.byTooltip('新規作成'), findsOneWidget);
    expect(find.byTooltip('記録一覧'), findsOneWidget);
    expect(find.byTooltip('予算'), findsNothing);

    await tester.tap(find.text('京都週末旅'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('旅程'), findsOneWidget);
    expect(find.byTooltip('予算'), findsOneWidget);
    expect(find.byTooltip('ナビ'), findsOneWidget);
    expect(find.byTooltip('レポート'), findsOneWidget);
    expect(find.byTooltip('新規作成'), findsNothing);
    expect(find.byTooltip('記録一覧'), findsNothing);
  });

  testWidgets('settings page keeps bottom navigation back to itineraries', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository(
      initialUser: const AppUser(
        uid: 'user-1',
        email: 'traveler@example.com',
        displayName: '旅人',
      ),
    );
    final itineraryRepository = FakeItineraryRepository(
      items: [
        Itinerary(
          id: 'trip-1',
          title: '京都週末旅',
          destination: '京都',
          startDate: DateTime(2026, 4, 20),
          endDate: DateTime(2026, 4, 22),
          ownerUid: 'user-1',
          memberIds: const ['user-1'],
          memberRoles: const {'user-1': 'owner'},
          createdAt: DateTime(2026, 4, 1),
          updatedAt: DateTime(2026, 4, 2),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLocaleProvider.overrideWith(FakeAppLocaleController.new),
          authRepositoryProvider.overrideWithValue(authRepository),
          itineraryRepositoryProvider.overrideWithValue(itineraryRepository),
          aiTripPlannerProvider.overrideWithValue(FakeAiTripPlanner()),
        ],
        child: const TravelLogsApp(),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ja.settingsTitle));
    await tester.pumpAndSettle();

    expect(find.text(ja.settingsTitle), findsOneWidget);

    await tester.tap(find.byTooltip('旅程'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(ja.tripsTitle),
      ),
      findsOneWidget,
    );
    expect(find.text('京都週末旅'), findsOneWidget);
  });

  test('AI drafts keep generated JSON for later persistence', () async {
    final planner = FakeAiTripPlanner();

    final draft = await planner.generatePlan(
      AiPlanRequest(
        title: 'Kyoto weekend',
        destination: 'Kyoto',
        startDate: DateTime(2026, 4, 20),
        endDate: DateTime(2026, 4, 21),
        travelStyle: 'walkable',
        companions: '2 adults',
        budgetLevel: 'mid',
        notes: 'none',
      ),
    );

    expect(draft.generatedJson['destination'], 'Kyoto');
    expect(draft.days.first.activities.first.locationName, 'Gion');
  });
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? initialUser}) : _currentUser = initialUser;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    _currentUser ??= const AppUser(
      uid: 'signed-in-user',
      email: 'signed-in@example.com',
      displayName: 'Signed In',
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}

class FakeAppLocaleController extends AppLocaleController {
  @override
  Locale build() => const Locale('ja');

  @override
  Future<void> setLocale(Locale locale) async {
    state = locale;
  }
}

class FakeItineraryRepository implements ItineraryRepository {
  FakeItineraryRepository({List<Itinerary>? items})
    : _items = items ?? const [];

  final List<Itinerary> _items;

  @override
  Future<void> addMemberByEmail({
    required String itineraryId,
    required String email,
    required ItineraryRole role,
  }) async {}

  @override
  Future<String> createItinerary({
    required AppUser owner,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required List<ItineraryDay> days,
  }) async {
    return 'new-trip';
  }

  @override
  Future<String> createItineraryFromDraft({
    required AppUser owner,
    required AiPlanDraft draft,
  }) async {
    return 'draft-trip';
  }

  @override
  Future<void> removeMember({
    required String itineraryId,
    required String memberUid,
  }) async {}

  @override
  Future<void> updateItineraryOverview({
    required String itineraryId,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
  }) async {}

  @override
  Stream<ItineraryDetail?> watchItineraryDetail(String itineraryId) {
    return Stream.value(
      ItineraryDetail(
        itinerary: _items.firstWhere(
          (item) => item.id == itineraryId,
          orElse: () => Itinerary(
            id: itineraryId,
            title: 'Untitled',
            destination: '',
            startDate: DateTime(2026, 4, 20),
            endDate: DateTime(2026, 4, 20),
            ownerUid: 'user-1',
            memberIds: const ['user-1'],
            memberRoles: const {'user-1': 'owner'},
            createdAt: DateTime(2026, 4, 1),
            updatedAt: DateTime(2026, 4, 1),
          ),
        ),
        members: const [],
        days: const [],
      ),
    );
  }

  @override
  Stream<List<Itinerary>> watchUserItineraries(String uid) {
    return Stream.value(_items);
  }
}

class FakeAiTripPlanner implements AiTripPlanner {
  @override
  Future<AiPlanDraft> generatePlan(AiPlanRequest request) async {
    return AiPlanDraft(
      title: request.title,
      destination: request.destination,
      startDate: request.startDate,
      endDate: request.endDate,
      generatedJson: {
        'title': request.title,
        'destination': request.destination,
      },
      days: [
        ItineraryDay(
          dayNumber: 1,
          date: request.startDate,
          summary: 'Arrival and central highlights',
          activities: const [
            ItineraryActivity(
              title: 'Check in',
              locationName: 'Gion',
              notes: 'Drop luggage and start on foot.',
            ),
          ],
        ),
      ],
    );
  }
}
