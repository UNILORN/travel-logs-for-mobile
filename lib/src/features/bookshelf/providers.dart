import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/providers.dart';
import 'data/firestore_trip_record_repository.dart';
import 'domain/trip_record_models.dart';
import 'domain/trip_record_repository.dart';

final tripRecordRepositoryProvider = Provider<TripRecordRepository>((ref) {
  return FirestoreTripRecordRepository(ref.watch(firestoreProvider));
});

final userTripRecordsProvider = StreamProvider<List<TripRecord>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return const Stream.empty();
  }

  return ref.watch(tripRecordRepositoryProvider).watchUserRecords(user.uid);
});

final tripRecordDetailProvider =
    StreamProvider.family<TripRecordDetail?, String>((ref, recordId) {
      return ref
          .watch(tripRecordRepositoryProvider)
          .watchRecordDetail(recordId);
    });
