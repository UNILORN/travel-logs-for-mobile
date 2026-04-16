import '../../bookshelf/domain/trip_record_models.dart';

enum TrackingStatus { idle, running, stopped, saving, error }

class CompletedTrackingSession {
  const CompletedTrackingSession({
    required this.sessionId,
    required this.startedAt,
    required this.endedAt,
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.transportLabel,
  });

  final String sessionId;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<TrackPoint> points;
  final double distanceMeters;
  final int durationSeconds;
  final String transportLabel;
}

class TrackingSessionState {
  const TrackingSessionState({
    required this.status,
    this.itineraryId,
    this.itineraryTitle,
    this.startedAt,
    this.endedAt,
    this.points = const [],
    this.distanceMeters = 0,
    this.errorMessage,
    this.savedRecordId,
  });

  final TrackingStatus status;
  final String? itineraryId;
  final String? itineraryTitle;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<TrackPoint> points;
  final double distanceMeters;
  final String? errorMessage;
  final String? savedRecordId;

  bool get isRunning => status == TrackingStatus.running;
  bool get isStopped => status == TrackingStatus.stopped;

  int get durationSeconds {
    final start = startedAt;
    final end = endedAt ?? DateTime.now();
    if (start == null) {
      return 0;
    }
    return end.difference(start).inSeconds.clamp(0, 1 << 31);
  }

  String get transportLabel {
    if (distanceMeters < 1200) {
      return 'walk';
    }
    if (distanceMeters > 5000) {
      return 'rail';
    }
    return 'mixed';
  }

  CompletedTrackingSession? toCompletedSession() {
    if (startedAt == null || endedAt == null || itineraryId == null) {
      return null;
    }
    return CompletedTrackingSession(
      sessionId: 'session-${startedAt!.millisecondsSinceEpoch}',
      startedAt: startedAt!,
      endedAt: endedAt!,
      points: points,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      transportLabel: transportLabel,
    );
  }

  TrackingSessionState copyWith({
    TrackingStatus? status,
    String? itineraryId,
    String? itineraryTitle,
    DateTime? startedAt,
    DateTime? endedAt,
    List<TrackPoint>? points,
    double? distanceMeters,
    String? errorMessage,
    String? savedRecordId,
    bool clearError = false,
    bool clearSavedRecord = false,
  }) {
    return TrackingSessionState(
      status: status ?? this.status,
      itineraryId: itineraryId ?? this.itineraryId,
      itineraryTitle: itineraryTitle ?? this.itineraryTitle,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      points: points ?? this.points,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      savedRecordId: clearSavedRecord
          ? null
          : savedRecordId ?? this.savedRecordId,
    );
  }

  static const idle = TrackingSessionState(status: TrackingStatus.idle);
}
