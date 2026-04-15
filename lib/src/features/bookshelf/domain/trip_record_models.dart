class TripRecord {
  const TripRecord({
    required this.id,
    required this.ownerUid,
    required this.itineraryId,
    required this.title,
    required this.destination,
    required this.status,
    required this.startedAt,
    required this.endedAt,
    required this.sessionCount,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.coverSummary,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerUid;
  final String? itineraryId;
  final String title;
  final String destination;
  final String status;
  final DateTime startedAt;
  final DateTime endedAt;
  final int sessionCount;
  final double distanceMeters;
  final int durationSeconds;
  final String coverSummary;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class TripRecordDetail {
  const TripRecordDetail({
    required this.record,
    required this.sessions,
  });

  final TripRecord record;
  final List<RecordedTripSession> sessions;
}

class RecordedTripSession {
  const RecordedTripSession({
    required this.id,
    required this.userUid,
    required this.startedAt,
    required this.endedAt,
    required this.status,
    required this.saveDecision,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.transportLabel,
    required this.points,
  });

  final String id;
  final String userUid;
  final DateTime startedAt;
  final DateTime endedAt;
  final String status;
  final String saveDecision;
  final double distanceMeters;
  final int durationSeconds;
  final String transportLabel;
  final List<TrackPoint> points;
}

class TrackPoint {
  const TrackPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.accuracy,
    this.speed,
    this.heading,
  });

  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;
  final double? speed;
  final double? heading;
}
