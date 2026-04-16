import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../auth/providers.dart';
import '../bookshelf/domain/trip_record_models.dart';
import '../bookshelf/providers.dart';
import '../itineraries/domain/itinerary_models.dart';
import 'domain/tracking_models.dart';

final trackingSessionControllerProvider =
    NotifierProvider<TrackingSessionController, TrackingSessionState>(
      TrackingSessionController.new,
    );

class TrackingSessionController extends Notifier<TrackingSessionState> {
  StreamSubscription<Position>? _positionSubscription;

  @override
  TrackingSessionState build() {
    ref.onDispose(() {
      _positionSubscription?.cancel();
    });
    return TrackingSessionState.idle;
  }

  Future<void> start(Itinerary itinerary) async {
    if (state.isRunning) {
      return;
    }

    try {
      final permission = await _ensurePermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = const TrackingSessionState(
          status: TrackingStatus.error,
          errorMessage: 'Location permission is required to start tracking.',
        );
        return;
      }

      await _positionSubscription?.cancel();
      final startedAt = DateTime.now();
      state = TrackingSessionState(
        status: TrackingStatus.running,
        itineraryId: itinerary.id,
        itineraryTitle: itinerary.title,
        startedAt: startedAt,
        points: const [],
        distanceMeters: 0,
      );

      _positionSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 10,
            ),
          ).listen(
            _appendPosition,
            onError: (Object error, StackTrace stackTrace) {
              state = state.copyWith(
                status: TrackingStatus.error,
                errorMessage: error.toString(),
              );
            },
          );

      final current = await Geolocator.getCurrentPosition();
      _appendPosition(current);
    } catch (error) {
      state = TrackingSessionState(
        status: TrackingStatus.error,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> stop() async {
    if (!state.isRunning) {
      return;
    }
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    state = state.copyWith(
      status: TrackingStatus.stopped,
      endedAt: DateTime.now(),
      clearError: true,
    );
  }

  Future<String?> save(Itinerary itinerary) async {
    final completed = state.toCompletedSession();
    if (completed == null) {
      return null;
    }

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      state = state.copyWith(
        status: TrackingStatus.error,
        errorMessage: 'You must be signed in to save a tracking session.',
      );
      return null;
    }

    state = state.copyWith(status: TrackingStatus.saving, clearError: true);

    try {
      final recordId = await ref
          .read(tripRecordRepositoryProvider)
          .saveTrackedSession(
            user: user,
            itinerary: itinerary,
            session: completed,
          );
      ref.invalidate(userTripRecordsProvider);
      state = TrackingSessionState(
        status: TrackingStatus.idle,
        savedRecordId: recordId,
      );
      return recordId;
    } catch (error) {
      state = state.copyWith(
        status: TrackingStatus.error,
        errorMessage: error.toString(),
      );
      return null;
    }
  }

  Future<void> discard() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    state = TrackingSessionState.idle;
  }

  void clearSavedRecord() {
    state = state.copyWith(clearSavedRecord: true);
  }

  void _appendPosition(Position position) {
    if (!state.isRunning) {
      return;
    }

    final nextPoint = TrackPoint(
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: position.timestamp,
      accuracy: position.accuracy,
      speed: position.speed,
      heading: position.heading,
    );

    final updatedPoints = [...state.points, nextPoint];
    final distanceMeters = _calculateDistance(updatedPoints);

    state = state.copyWith(
      points: updatedPoints,
      distanceMeters: distanceMeters,
      clearError: true,
    );
  }

  double _calculateDistance(List<TrackPoint> points) {
    if (points.length < 2) {
      return 0;
    }

    var total = 0.0;
    for (var index = 1; index < points.length; index += 1) {
      final previous = points[index - 1];
      final current = points[index];
      total += Geolocator.distanceBetween(
        previous.latitude,
        previous.longitude,
        current.latitude,
        current.longitude,
      );
    }
    return total;
  }

  Future<LocationPermission> _ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw StateError('Location services are disabled on this device.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }
}
