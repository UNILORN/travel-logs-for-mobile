import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/firebase_ai_trip_planner.dart';
import 'domain/ai_trip_planner.dart';

final aiTripPlannerProvider = Provider<AiTripPlanner>((ref) {
  return FirebaseAiTripPlanner();
});
