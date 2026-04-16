import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/source_trip_seed.dart';
import 'domain/source_trip_models.dart';

final sourceTripControllerProvider =
    NotifierProvider<SourceTripController, List<SourceTrip>>(
      SourceTripController.new,
    );

final sourceTripProvider = Provider.family<SourceTrip?, String>((ref, tripId) {
  for (final trip in ref.watch(sourceTripControllerProvider)) {
    if (trip.id == tripId) {
      return trip;
    }
  }
  return null;
});

class SourceTripController extends Notifier<List<SourceTrip>> {
  @override
  List<SourceTrip> build() => sourceTripSeed;

  void archiveTrip(String tripId) {
    state = [
      for (final trip in state)
        if (trip.id == tripId)
          trip.copyWith(status: SourceTripStatus.archived)
        else
          trip,
    ];
  }
}
