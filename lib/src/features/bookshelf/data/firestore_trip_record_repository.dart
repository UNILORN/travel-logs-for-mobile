import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../features/auth/domain/app_user.dart';
import '../../../features/itineraries/domain/itinerary_models.dart';
import '../../../features/tracking/domain/tracking_models.dart';
import '../domain/trip_record_models.dart';
import '../domain/trip_record_repository.dart';

class FirestoreTripRecordRepository implements TripRecordRepository {
  FirestoreTripRecordRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _records {
    return _firestore.collection('trip_records');
  }

  @override
  Stream<List<TripRecord>> watchUserRecords(String uid) {
    return _records
        .where('ownerUid', isEqualTo: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _TripRecordDto.fromFirestore(doc).toDomain())
              .toList(),
        );
  }

  @override
  Stream<TripRecordDetail?> watchRecordDetail(String recordId) {
    return _records.doc(recordId).snapshots().asyncMap((doc) async {
      if (!doc.exists) {
        return null;
      }

      final record = _TripRecordDto.fromFirestore(doc).toDomain();
      final sessionsSnapshot = await doc.reference
          .collection('sessions')
          .orderBy('startedAt', descending: true)
          .get();

      final sessions = <RecordedTripSession>[];
      for (final sessionDoc in sessionsSnapshot.docs) {
        final pointsSnapshot = await sessionDoc.reference
            .collection('track_points')
            .orderBy('timestamp')
            .get();
        sessions.add(
          _RecordedTripSessionDto.fromFirestore(
            sessionDoc,
            pointsSnapshot.docs,
          ).toDomain(),
        );
      }

      return TripRecordDetail(record: record, sessions: sessions);
    });
  }

  @override
  Future<String> saveTrackedSession({
    required AppUser user,
    required Itinerary itinerary,
    required CompletedTrackingSession session,
  }) async {
    final recordRef = _records.doc();
    final sessionRef = recordRef.collection('sessions').doc(session.sessionId);
    final batch = _firestore.batch();

    batch.set(
      recordRef,
      _TripRecordDto.forCreate(
        id: recordRef.id,
        ownerUid: user.uid,
        itineraryId: itinerary.id,
        title: itinerary.title,
        destination: itinerary.destination,
        startedAt: session.startedAt,
        endedAt: session.endedAt,
        sessionCount: 1,
        distanceMeters: session.distanceMeters,
        durationSeconds: session.durationSeconds,
        coverSummary: 'Saved from mobile tracking session',
      ).toDocument(),
    );

    batch.set(
      sessionRef,
      _RecordedTripSessionDto.forCreate(
        id: session.sessionId,
        userUid: user.uid,
        startedAt: session.startedAt,
        endedAt: session.endedAt,
        distanceMeters: session.distanceMeters,
        durationSeconds: session.durationSeconds,
        transportLabel: session.transportLabel,
      ).toDocument(),
    );

    for (var index = 0; index < session.points.length; index += 1) {
      final point = session.points[index];
      batch.set(
        sessionRef.collection('track_points').doc('point-$index'),
        _TrackPointDto.fromDomain(point).toDocument(),
      );
    }

    await batch.commit();
    return recordRef.id;
  }
}

class _TripRecordDto {
  const _TripRecordDto({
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

  factory _TripRecordDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return _TripRecordDto(
      id: doc.id,
      ownerUid: data['ownerUid'] as String? ?? '',
      itineraryId: data['itineraryId'] as String?,
      title: data['title'] as String? ?? 'Untitled record',
      destination: data['destination'] as String? ?? '',
      status: data['status'] as String? ?? 'saved',
      startedAt: _toDateTime(data['startedAt']),
      endedAt: _toDateTime(data['endedAt']),
      sessionCount: data['sessionCount'] as int? ?? 0,
      distanceMeters: (data['distanceMeters'] as num? ?? 0).toDouble(),
      durationSeconds: data['durationSeconds'] as int? ?? 0,
      coverSummary: data['coverSummary'] as String? ?? '',
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  factory _TripRecordDto.forCreate({
    required String id,
    required String ownerUid,
    required String itineraryId,
    required String title,
    required String destination,
    required DateTime startedAt,
    required DateTime endedAt,
    required int sessionCount,
    required double distanceMeters,
    required int durationSeconds,
    required String coverSummary,
  }) {
    final now = DateTime.now();
    return _TripRecordDto(
      id: id,
      ownerUid: ownerUid,
      itineraryId: itineraryId,
      title: title,
      destination: destination,
      status: 'saved',
      startedAt: startedAt,
      endedAt: endedAt,
      sessionCount: sessionCount,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      coverSummary: coverSummary,
      createdAt: now,
      updatedAt: now,
    );
  }

  TripRecord toDomain() {
    return TripRecord(
      id: id,
      ownerUid: ownerUid,
      itineraryId: itineraryId,
      title: title,
      destination: destination,
      status: status,
      startedAt: startedAt,
      endedAt: endedAt,
      sessionCount: sessionCount,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      coverSummary: coverSummary,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, Object?> toDocument() {
    return {
      'ownerUid': ownerUid,
      'itineraryId': itineraryId,
      'title': title,
      'destination': destination,
      'status': status,
      'startedAt': Timestamp.fromDate(startedAt),
      'endedAt': Timestamp.fromDate(endedAt),
      'sessionCount': sessionCount,
      'distanceMeters': distanceMeters,
      'durationSeconds': durationSeconds,
      'coverSummary': coverSummary,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class _RecordedTripSessionDto {
  const _RecordedTripSessionDto({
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

  factory _RecordedTripSessionDto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> pointDocs,
  ) {
    final data = doc.data();
    return _RecordedTripSessionDto(
      id: doc.id,
      userUid: data['userUid'] as String? ?? '',
      startedAt: _toDateTime(data['startedAt']),
      endedAt: _toDateTime(data['endedAt']),
      status: data['status'] as String? ?? 'saved',
      saveDecision: data['saveDecision'] as String? ?? 'saved',
      distanceMeters: (data['distanceMeters'] as num? ?? 0).toDouble(),
      durationSeconds: data['durationSeconds'] as int? ?? 0,
      transportLabel: data['transportLabel'] as String? ?? 'mixed',
      points: pointDocs
          .map((doc) => _TrackPointDto.fromFirestore(doc).toDomain())
          .toList(),
    );
  }

  factory _RecordedTripSessionDto.forCreate({
    required String id,
    required String userUid,
    required DateTime startedAt,
    required DateTime endedAt,
    required double distanceMeters,
    required int durationSeconds,
    required String transportLabel,
  }) {
    return _RecordedTripSessionDto(
      id: id,
      userUid: userUid,
      startedAt: startedAt,
      endedAt: endedAt,
      status: 'saved',
      saveDecision: 'saved',
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      transportLabel: transportLabel,
      points: const [],
    );
  }

  RecordedTripSession toDomain() {
    return RecordedTripSession(
      id: id,
      userUid: userUid,
      startedAt: startedAt,
      endedAt: endedAt,
      status: status,
      saveDecision: saveDecision,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      transportLabel: transportLabel,
      points: points,
    );
  }

  Map<String, Object?> toDocument() {
    return {
      'userUid': userUid,
      'startedAt': Timestamp.fromDate(startedAt),
      'endedAt': Timestamp.fromDate(endedAt),
      'status': status,
      'saveDecision': saveDecision,
      'distanceMeters': distanceMeters,
      'durationSeconds': durationSeconds,
      'transportLabel': transportLabel,
    };
  }
}

class _TrackPointDto {
  const _TrackPointDto({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.accuracy,
    required this.speed,
    required this.heading,
  });

  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;
  final double? speed;
  final double? heading;

  factory _TrackPointDto.fromDomain(TrackPoint point) {
    return _TrackPointDto(
      latitude: point.latitude,
      longitude: point.longitude,
      timestamp: point.timestamp,
      accuracy: point.accuracy,
      speed: point.speed,
      heading: point.heading,
    );
  }

  factory _TrackPointDto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return _TrackPointDto(
      latitude: (data['lat'] as num? ?? 0).toDouble(),
      longitude: (data['lng'] as num? ?? 0).toDouble(),
      timestamp: _toDateTime(data['timestamp']),
      accuracy: (data['accuracy'] as num? ?? 0).toDouble(),
      speed: (data['speed'] as num?)?.toDouble(),
      heading: (data['heading'] as num?)?.toDouble(),
    );
  }

  TrackPoint toDomain() {
    return TrackPoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: timestamp,
      accuracy: accuracy,
      speed: speed,
      heading: heading,
    );
  }

  Map<String, Object?> toDocument() {
    return {
      'lat': latitude,
      'lng': longitude,
      'timestamp': Timestamp.fromDate(timestamp),
      'accuracy': accuracy,
      'speed': speed,
      'heading': heading,
    };
  }
}

DateTime _toDateTime(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  return DateTime.now();
}
