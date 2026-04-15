abstract class NavigationScheduler {
  Future<void> scheduleForItinerary(String itineraryId);
}

class NoopNavigationScheduler implements NavigationScheduler {
  @override
  Future<void> scheduleForItinerary(String itineraryId) async {}
}
