import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/itinerary_models.dart';

class ItineraryMemberDto {
  const ItineraryMemberDto({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final ItineraryRole role;

  factory ItineraryMemberDto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ItineraryMemberDto(
      uid: data['uid'] as String? ?? doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      role: ItineraryRole.fromName(data['role'] as String? ?? 'viewer'),
    );
  }

  factory ItineraryMemberDto.fromDomain(ItineraryMember member) {
    return ItineraryMemberDto(
      uid: member.uid,
      email: member.email,
      displayName: member.displayName,
      role: member.role,
    );
  }

  ItineraryMember toDomain() {
    return ItineraryMember(
      uid: uid,
      email: email,
      displayName: displayName,
      role: role,
    );
  }

  Map<String, Object?> toDocument() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
