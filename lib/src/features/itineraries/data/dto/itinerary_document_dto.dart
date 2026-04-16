import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/itinerary_models.dart';

class ItineraryDocumentDto {
  const ItineraryDocumentDto({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.ownerUid,
    required this.memberIds,
    required this.memberRoles,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String ownerUid;
  final List<String> memberIds;
  final Map<String, String> memberRoles;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ItineraryDocumentDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    final memberRolesRaw = Map<String, dynamic>.from(
      data['memberRoles'] as Map<String, dynamic>? ?? const {},
    );

    return ItineraryDocumentDto(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled trip',
      destination: data['destination'] as String? ?? '',
      startDate: _timestampToDateTime(data['startDate']),
      endDate: _timestampToDateTime(data['endDate']),
      ownerUid: data['ownerUid'] as String? ?? '',
      memberIds: List<String>.from(
        data['memberIds'] as List<dynamic>? ?? const [],
      ),
      memberRoles: memberRolesRaw.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      visibility: data['visibility'] as String? ?? 'private',
      createdAt: _timestampToDateTime(data['createdAt']),
      updatedAt: _timestampToDateTime(data['updatedAt']),
    );
  }

  factory ItineraryDocumentDto.forCreate({
    required String id,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String ownerUid,
    required List<String> memberIds,
    required Map<String, String> memberRoles,
  }) {
    final now = DateTime.now();
    return ItineraryDocumentDto(
      id: id,
      title: title.trim(),
      destination: destination.trim(),
      startDate: startDate,
      endDate: endDate,
      ownerUid: ownerUid,
      memberIds: memberIds,
      memberRoles: memberRoles,
      visibility: 'private',
      createdAt: now,
      updatedAt: now,
    );
  }

  Itinerary toDomain() {
    return Itinerary(
      id: id,
      title: title,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      ownerUid: ownerUid,
      memberIds: memberIds,
      memberRoles: memberRoles,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, Object?> toCreateDocument() {
    return {
      'title': title,
      'destination': destination,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'ownerUid': ownerUid,
      'memberIds': memberIds,
      'memberRoles': memberRoles,
      'visibility': visibility,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, Object?> toOverviewUpdateDocument() {
    return {
      'title': title,
      'destination': destination,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime _timestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.now();
  }
}
