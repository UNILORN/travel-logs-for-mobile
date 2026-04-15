import 'package:cloud_firestore/cloud_firestore.dart';

import '../../ai/domain/ai_trip_planner.dart';
import '../../auth/domain/app_user.dart';
import '../domain/itinerary_models.dart';
import '../domain/itinerary_repository.dart';

class FirestoreItineraryRepository implements ItineraryRepository {
  FirestoreItineraryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _itineraries {
    return _firestore.collection('itineraries');
  }

  @override
  Stream<List<Itinerary>> watchUserItineraries(String uid) {
    return _itineraries
        .where('memberIds', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => _itineraryFromDoc(doc)).toList(),
        );
  }

  @override
  Stream<ItineraryDetail?> watchItineraryDetail(String itineraryId) {
    return _itineraries.doc(itineraryId).snapshots().asyncMap((doc) async {
      if (!doc.exists) {
        return null;
      }

      final itinerary = _itineraryFromDoc(doc);
      final membersSnapshot =
          await doc.reference.collection('members').orderBy('email').get();
      final daysSnapshot =
          await doc.reference.collection('days').orderBy('dayNumber').get();

      return ItineraryDetail(
        itinerary: itinerary,
        members: membersSnapshot.docs.map(_memberFromDoc).toList(),
        days: daysSnapshot.docs.map(_dayFromDoc).toList(),
      );
    });
  }

  @override
  Future<String> createItinerary({
    required AppUser owner,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required List<ItineraryDay> days,
  }) async {
    final doc = _itineraries.doc();
    final ownerRole = {owner.uid: ItineraryRole.owner.name};
    final batch = _firestore.batch();

    batch.set(doc, {
      'title': title.trim(),
      'destination': destination.trim(),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'ownerUid': owner.uid,
      'memberIds': [owner.uid],
      'memberRoles': ownerRole,
      'visibility': 'private',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(doc.collection('members').doc(owner.uid), {
      'uid': owner.uid,
      'email': owner.email,
      'displayName': owner.displayName,
      'role': ItineraryRole.owner.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final day in days) {
      batch.set(doc.collection('days').doc('day-${day.dayNumber}'), {
        'dayNumber': day.dayNumber,
        'date': Timestamp.fromDate(day.date),
        'summary': day.summary,
        'activities': day.activities.map(_activityToMap).toList(),
      });
    }

    await batch.commit();
    return doc.id;
  }

  @override
  Future<String> createItineraryFromDraft({
    required AppUser owner,
    required AiPlanDraft draft,
  }) {
    return createItinerary(
      owner: owner,
      title: draft.title,
      destination: draft.destination,
      startDate: draft.startDate,
      endDate: draft.endDate,
      days: draft.days,
    );
  }

  @override
  Future<void> updateItineraryOverview({
    required String itineraryId,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _itineraries.doc(itineraryId).update({
      'title': title.trim(),
      'destination': destination.trim(),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> addMemberByEmail({
    required String itineraryId,
    required String email,
    required ItineraryRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final userSnapshot =
        await _firestore
            .collection('users')
            .where('emailLower', isEqualTo: normalizedEmail)
            .limit(1)
            .get();

    if (userSnapshot.docs.isEmpty) {
      throw StateError('No registered user was found for $normalizedEmail.');
    }

    final userData = userSnapshot.docs.single.data();
    final itineraryRef = _itineraries.doc(itineraryId);

    await _firestore.runTransaction((transaction) async {
      final itineraryDoc = await transaction.get(itineraryRef);
      final currentMemberIds = List<String>.from(
        itineraryDoc.data()?['memberIds'] as List<dynamic>? ?? const [],
      );
      final currentRoles = Map<String, dynamic>.from(
        itineraryDoc.data()?['memberRoles'] as Map<String, dynamic>? ?? const {},
      );
      final memberUid = userData['uid'] as String;

      if (!currentMemberIds.contains(memberUid)) {
        currentMemberIds.add(memberUid);
      }
      currentRoles[memberUid] = role.name;

      transaction.update(itineraryRef, {
        'memberIds': currentMemberIds,
        'memberRoles': currentRoles,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(itineraryRef.collection('members').doc(memberUid), {
        'uid': memberUid,
        'email': userData['email'],
        'displayName': userData['displayName'],
        'role': role.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> removeMember({
    required String itineraryId,
    required String memberUid,
  }) async {
    final itineraryRef = _itineraries.doc(itineraryId);

    await _firestore.runTransaction((transaction) async {
      final itineraryDoc = await transaction.get(itineraryRef);
      final data = itineraryDoc.data();
      if (data == null) {
        throw StateError('Itinerary not found.');
      }

      if (data['ownerUid'] == memberUid) {
        throw StateError('The owner cannot be removed from the itinerary.');
      }

      final memberIds = List<String>.from(data['memberIds'] as List<dynamic>);
      final memberRoles = Map<String, dynamic>.from(
        data['memberRoles'] as Map<String, dynamic>,
      );

      memberIds.removeWhere((uid) => uid == memberUid);
      memberRoles.remove(memberUid);

      transaction.update(itineraryRef, {
        'memberIds': memberIds,
        'memberRoles': memberRoles,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.delete(itineraryRef.collection('members').doc(memberUid));
    });
  }

  Itinerary _itineraryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    final memberRolesRaw = Map<String, dynamic>.from(
      data['memberRoles'] as Map<String, dynamic>? ?? const {},
    );

    return Itinerary(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled trip',
      destination: data['destination'] as String? ?? '',
      startDate: _timestampToDateTime(data['startDate']),
      endDate: _timestampToDateTime(data['endDate']),
      ownerUid: data['ownerUid'] as String? ?? '',
      memberIds: List<String>.from(data['memberIds'] as List<dynamic>? ?? const []),
      memberRoles: memberRolesRaw.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      createdAt: _timestampToDateTime(data['createdAt']),
      updatedAt: _timestampToDateTime(data['updatedAt']),
    );
  }

  ItineraryMember _memberFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ItineraryMember(
      uid: data['uid'] as String? ?? doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      role: ItineraryRole.fromName(data['role'] as String? ?? 'viewer'),
    );
  }

  ItineraryDay _dayFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ItineraryDay(
      dayNumber: data['dayNumber'] as int? ?? 1,
      date: _timestampToDateTime(data['date']),
      summary: data['summary'] as String? ?? '',
      activities:
          (data['activities'] as List<dynamic>? ?? const [])
              .map(
                (raw) => _activityFromMap(Map<String, dynamic>.from(raw as Map)),
              )
              .toList(),
    );
  }

  ItineraryActivity _activityFromMap(Map<String, dynamic> data) {
    return ItineraryActivity(
      title: data['title'] as String? ?? '',
      locationName: data['locationName'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      startsAt: _nullableTimestampToDateTime(data['startsAt']),
      endsAt: _nullableTimestampToDateTime(data['endsAt']),
    );
  }

  Map<String, Object?> _activityToMap(ItineraryActivity activity) {
    return {
      'title': activity.title,
      'locationName': activity.locationName,
      'notes': activity.notes,
      'startsAt': activity.startsAt == null
          ? null
          : Timestamp.fromDate(activity.startsAt!),
      'endsAt': activity.endsAt == null
          ? null
          : Timestamp.fromDate(activity.endsAt!),
    };
  }

  DateTime _timestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.now();
  }

  DateTime? _nullableTimestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }
}
