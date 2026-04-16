import '../../auth/domain/app_user.dart';
import '../../itineraries/domain/itinerary_models.dart';
import '../../tracking/domain/tracking_models.dart';
import 'trip_record_models.dart';

abstract class TripRecordRepository {
  Stream<List<TripRecord>> watchUserRecords(String uid);

  Stream<TripRecordDetail?> watchRecordDetail(String recordId);

  Future<String> saveTrackedSession({
    required AppUser user,
    required Itinerary itinerary,
    required CompletedTrackingSession session,
  });
}
