import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../features/auth/data/dto/user_directory_entry_dto.dart';
import '../../ai/domain/ai_trip_planner.dart';
import '../../auth/domain/app_user.dart';
import 'dto/itinerary_day_dto.dart';
import 'dto/itinerary_document_dto.dart';
import 'dto/itinerary_member_dto.dart';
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
          (snapshot) => snapshot.docs
              .map((doc) => ItineraryDocumentDto.fromFirestore(doc).toDomain())
              .toList(),
        );
  }

  @override
  Stream<ItineraryDetail?> watchItineraryDetail(String itineraryId) {
    return _itineraries.doc(itineraryId).snapshots().asyncMap((doc) async {
      if (!doc.exists) {
        return null;
      }

      final itinerary = ItineraryDocumentDto.fromFirestore(doc).toDomain();
      final membersSnapshot = await doc.reference
          .collection('members')
          .orderBy('email')
          .get();
      final daysSnapshot = await doc.reference
          .collection('days')
          .orderBy('dayNumber')
          .get();

      return ItineraryDetail(
        itinerary: itinerary,
        members: membersSnapshot.docs
            .map(
              (member) => ItineraryMemberDto.fromFirestore(member).toDomain(),
            )
            .toList(),
        days: daysSnapshot.docs
            .map((day) => ItineraryDayDto.fromFirestore(day).toDomain())
            .toList(),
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
    final overviewDto = ItineraryDocumentDto.forCreate(
      id: doc.id,
      title: title,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      ownerUid: owner.uid,
      memberIds: [owner.uid],
      memberRoles: {owner.uid: ItineraryRole.owner.name},
    );
    final batch = _firestore.batch();

    batch.set(doc, overviewDto.toCreateDocument());

    batch.set(
      doc.collection('members').doc(owner.uid),
      ItineraryMemberDto.fromDomain(
        ItineraryMember(
          uid: owner.uid,
          email: owner.email,
          displayName: owner.displayName,
          role: ItineraryRole.owner,
        ),
      ).toDocument(),
    );

    for (final day in days) {
      final dayDto = ItineraryDayDto.fromDomain(day);
      batch.set(
        doc.collection('days').doc('day-${day.dayNumber}'),
        dayDto.toDocument(),
      );
    }

    await batch.commit();
    return doc.id;
  }

  @override
  Future<String> createItineraryFromDraft({
    required AppUser owner,
    required AiPlanDraft draft,
  }) async {
    final doc = _itineraries.doc();
    final overviewDto = ItineraryDocumentDto.forCreate(
      id: doc.id,
      title: draft.title,
      destination: draft.destination,
      startDate: draft.startDate,
      endDate: draft.endDate,
      ownerUid: owner.uid,
      memberIds: [owner.uid],
      memberRoles: {owner.uid: ItineraryRole.owner.name},
    );
    final batch = _firestore.batch();

    batch.set(doc, overviewDto.toCreateDocument());
    batch.set(
      doc.collection('members').doc(owner.uid),
      ItineraryMemberDto.fromDomain(
        ItineraryMember(
          uid: owner.uid,
          email: owner.email,
          displayName: owner.displayName,
          role: ItineraryRole.owner,
        ),
      ).toDocument(),
    );

    for (final day in draft.days) {
      final dayDto = ItineraryDayDto.fromDomain(day);
      batch.set(
        doc.collection('days').doc('day-${day.dayNumber}'),
        dayDto.toDocument(),
      );
    }

    batch.set(doc.collection('ai_runs').doc(), {
      'model': 'gemini-2.5-flash',
      'status': 'saved',
      'generatedJson': draft.generatedJson,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    return doc.id;
  }

  @override
  Future<void> updateItineraryOverview({
    required String itineraryId,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final dto = ItineraryDocumentDto.forCreate(
      id: itineraryId,
      title: title,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      ownerUid: '',
      memberIds: const [],
      memberRoles: const {},
    );
    return _itineraries.doc(itineraryId).update(dto.toOverviewUpdateDocument());
  }

  @override
  Future<void> addMemberByEmail({
    required String itineraryId,
    required String email,
    required ItineraryRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final userSnapshot = await _firestore
        .collection('user_directory')
        .where('emailLower', isEqualTo: normalizedEmail)
        .limit(1)
        .get();

    if (userSnapshot.docs.isEmpty) {
      throw StateError('No registered user was found for $normalizedEmail.');
    }

    final directoryEntry = UserDirectoryEntryDto.fromDocument(
      userSnapshot.docs.single.data(),
    );
    final itineraryRef = _itineraries.doc(itineraryId);

    await _firestore.runTransaction((transaction) async {
      final itineraryDoc = await transaction.get(itineraryRef);
      final currentMemberIds = List<String>.from(
        itineraryDoc.data()?['memberIds'] as List<dynamic>? ?? const [],
      );
      final currentRoles = Map<String, dynamic>.from(
        itineraryDoc.data()?['memberRoles'] as Map<String, dynamic>? ??
            const {},
      );
      final memberUid = directoryEntry.uid;

      if (!currentMemberIds.contains(memberUid)) {
        currentMemberIds.add(memberUid);
      }
      currentRoles[memberUid] = role.name;

      transaction.update(itineraryRef, {
        'memberIds': currentMemberIds,
        'memberRoles': currentRoles,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(
        itineraryRef.collection('members').doc(memberUid),
        ItineraryMemberDto(
          uid: memberUid,
          email: directoryEntry.email,
          displayName: directoryEntry.displayName,
          role: role,
        ).toDocument(),
        SetOptions(merge: true),
      );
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
}
