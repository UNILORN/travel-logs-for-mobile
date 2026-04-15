import '../../ai/domain/ai_trip_planner.dart';
import '../../auth/domain/app_user.dart';
import 'itinerary_models.dart';

abstract class ItineraryRepository {
  Stream<List<Itinerary>> watchUserItineraries(String uid);

  Stream<ItineraryDetail?> watchItineraryDetail(String itineraryId);

  Future<String> createItinerary({
    required AppUser owner,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required List<ItineraryDay> days,
  });

  Future<String> createItineraryFromDraft({
    required AppUser owner,
    required AiPlanDraft draft,
  });

  Future<void> updateItineraryOverview({
    required String itineraryId,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<void> addMemberByEmail({
    required String itineraryId,
    required String email,
    required ItineraryRole role,
  });

  Future<void> removeMember({
    required String itineraryId,
    required String memberUid,
  });
}
