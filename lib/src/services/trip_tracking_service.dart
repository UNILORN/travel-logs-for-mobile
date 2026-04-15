abstract class TripTrackingService {
  Future<void> startTracking(String itineraryId);

  Future<void> stopTracking(String itineraryId);
}

class NoopTripTrackingService implements TripTrackingService {
  @override
  Future<void> startTracking(String itineraryId) async {}

  @override
  Future<void> stopTracking(String itineraryId) async {}
}
