import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/itinerary_models.dart';

class ItineraryDayDto {
  const ItineraryDayDto({
    required this.dayNumber,
    required this.date,
    required this.summary,
    required this.activities,
  });

  final int dayNumber;
  final DateTime date;
  final String summary;
  final List<ItineraryActivityDto> activities;

  factory ItineraryDayDto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ItineraryDayDto(
      dayNumber: data['dayNumber'] as int? ?? 1,
      date: _timestampToDateTime(data['date']),
      summary: data['summary'] as String? ?? '',
      activities:
          (data['activities'] as List<dynamic>? ?? const [])
              .map(
                (raw) => ItineraryActivityDto.fromMap(
                  Map<String, dynamic>.from(raw as Map),
                ),
              )
              .toList(),
    );
  }

  factory ItineraryDayDto.fromDomain(ItineraryDay day) {
    return ItineraryDayDto(
      dayNumber: day.dayNumber,
      date: day.date,
      summary: day.summary,
      activities: day.activities.map(ItineraryActivityDto.fromDomain).toList(),
    );
  }

  ItineraryDay toDomain() {
    return ItineraryDay(
      dayNumber: dayNumber,
      date: date,
      summary: summary,
      activities: activities.map((activity) => activity.toDomain()).toList(),
    );
  }

  Map<String, Object?> toDocument() {
    return {
      'dayNumber': dayNumber,
      'date': Timestamp.fromDate(date),
      'summary': summary,
      'activities': activities.map((activity) => activity.toMap()).toList(),
    };
  }

  static DateTime _timestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.now();
  }
}

class ItineraryActivityDto {
  const ItineraryActivityDto({
    required this.title,
    required this.locationName,
    required this.notes,
    required this.startsAt,
    required this.endsAt,
  });

  final String title;
  final String locationName;
  final String notes;
  final DateTime? startsAt;
  final DateTime? endsAt;

  factory ItineraryActivityDto.fromMap(Map<String, dynamic> data) {
    return ItineraryActivityDto(
      title: data['title'] as String? ?? '',
      locationName: data['locationName'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      startsAt: _nullableTimestampToDateTime(data['startsAt']),
      endsAt: _nullableTimestampToDateTime(data['endsAt']),
    );
  }

  factory ItineraryActivityDto.fromDomain(ItineraryActivity activity) {
    return ItineraryActivityDto(
      title: activity.title,
      locationName: activity.locationName,
      notes: activity.notes,
      startsAt: activity.startsAt,
      endsAt: activity.endsAt,
    );
  }

  ItineraryActivity toDomain() {
    return ItineraryActivity(
      title: title,
      locationName: locationName,
      notes: notes,
      startsAt: startsAt,
      endsAt: endsAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'locationName': locationName,
      'notes': notes,
      'startsAt': startsAt == null ? null : Timestamp.fromDate(startsAt!),
      'endsAt': endsAt == null ? null : Timestamp.fromDate(endsAt!),
    };
  }

  static DateTime? _nullableTimestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }
}
