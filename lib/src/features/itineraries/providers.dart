import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/providers.dart';
import 'data/firestore_itinerary_repository.dart';
import 'domain/itinerary_models.dart';
import 'domain/itinerary_repository.dart';

final itineraryRepositoryProvider = Provider<ItineraryRepository>((ref) {
  return FirestoreItineraryRepository(ref.watch(firestoreProvider));
});

final userItinerariesProvider = StreamProvider<List<Itinerary>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return const Stream.empty();
  }

  return ref.watch(itineraryRepositoryProvider).watchUserItineraries(user.uid);
});

final itineraryDetailProvider =
    StreamProvider.family<ItineraryDetail?, String>((ref, itineraryId) {
      return ref
          .watch(itineraryRepositoryProvider)
          .watchItineraryDetail(itineraryId);
    });
