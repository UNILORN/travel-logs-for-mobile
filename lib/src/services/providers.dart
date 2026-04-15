import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'navigation_scheduler.dart';
import 'trip_tracking_service.dart';

final navigationSchedulerProvider = Provider<NavigationScheduler>((ref) {
  return NoopNavigationScheduler();
});

final tripTrackingServiceProvider = Provider<TripTrackingService>((ref) {
  return NoopTripTrackingService();
});
