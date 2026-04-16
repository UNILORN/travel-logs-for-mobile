class Itinerary {
  const Itinerary({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.ownerUid,
    required this.memberIds,
    required this.memberRoles,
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
  final DateTime createdAt;
  final DateTime updatedAt;

  bool canEdit(String uid) {
    final role = memberRoles[uid];
    return role == ItineraryRole.owner.name ||
        role == ItineraryRole.editor.name;
  }
}

class ItineraryDetail {
  const ItineraryDetail({
    required this.itinerary,
    required this.members,
    required this.days,
  });

  final Itinerary itinerary;
  final List<ItineraryMember> members;
  final List<ItineraryDay> days;
}

class ItineraryMember {
  const ItineraryMember({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final ItineraryRole role;
}

class ItineraryDay {
  const ItineraryDay({
    required this.dayNumber,
    required this.date,
    required this.summary,
    required this.activities,
  });

  final int dayNumber;
  final DateTime date;
  final String summary;
  final List<ItineraryActivity> activities;
}

class ItineraryActivity {
  const ItineraryActivity({
    required this.title,
    required this.locationName,
    required this.notes,
    this.startsAt,
    this.endsAt,
  });

  final String title;
  final String locationName;
  final String notes;
  final DateTime? startsAt;
  final DateTime? endsAt;
}

enum ItineraryRole {
  owner,
  editor,
  viewer;

  static ItineraryRole fromName(String value) {
    return ItineraryRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => ItineraryRole.viewer,
    );
  }
}
