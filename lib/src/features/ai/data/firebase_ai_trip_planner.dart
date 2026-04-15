import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../../itineraries/domain/itinerary_models.dart';
import '../domain/ai_trip_planner.dart';

class FirebaseAiTripPlanner implements AiTripPlanner {
  FirebaseAiTripPlanner({FirebaseAI? firebaseAi})
    : _firebaseAi = firebaseAi ?? FirebaseAI.googleAI();

  final FirebaseAI _firebaseAi;

  @override
  Future<AiPlanDraft> generatePlan(AiPlanRequest request) async {
    final model = _firebaseAi.generativeModel(model: 'gemini-2.5-flash');
    final response = await model.generateContent([
      Content.text(_buildPrompt(request)),
    ]);

    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw StateError('Gemini returned an empty itinerary draft.');
    }

    final parsed = _parseDraft(text);
    return AiPlanDraft(
      title: (parsed['title'] as String?)?.trim().isNotEmpty == true
          ? parsed['title'] as String
          : request.title,
      destination: (parsed['destination'] as String?)?.trim().isNotEmpty == true
          ? parsed['destination'] as String
          : request.destination,
      startDate: request.startDate,
      endDate: request.endDate,
      days: _parseDays(parsed['days'] as List<dynamic>? ?? const []),
      generatedJson: parsed,
    );
  }

  String _buildPrompt(AiPlanRequest request) {
    return '''
You are generating a collaborative travel itinerary for a mobile app.
Return valid JSON only. Do not include markdown fences.

Schema:
{
  "title": "string",
  "destination": "string",
  "days": [
    {
      "dayNumber": 1,
      "date": "YYYY-MM-DD",
      "summary": "string",
      "activities": [
        {
          "title": "string",
          "locationName": "string",
          "notes": "string"
        }
      ]
    }
  ]
}

Trip title: ${request.title}
Destination: ${request.destination}
Start date: ${_dateLabel(request.startDate)}
End date: ${_dateLabel(request.endDate)}
Travel style: ${request.travelStyle}
Companions: ${request.companions}
Budget level: ${request.budgetLevel}
Additional notes: ${request.notes}

Requirements:
- Create one entry per trip day.
- Keep activities realistic and geographically coherent.
- Mention transit assumptions in notes when useful.
- Make each day summary concise.
''';
  }

  Map<String, dynamic> _parseDraft(String rawText) {
    final cleaned = rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  List<ItineraryDay> _parseDays(List<dynamic> rawDays) {
    return rawDays.map((rawDay) {
      final day = Map<String, dynamic>.from(rawDay as Map);
      return ItineraryDay(
        dayNumber: day['dayNumber'] as int? ?? 1,
        date: DateTime.tryParse(day['date'] as String? ?? '') ?? DateTime.now(),
        summary: day['summary'] as String? ?? '',
        activities:
            (day['activities'] as List<dynamic>? ?? const [])
                .map((rawActivity) {
                  final activity = Map<String, dynamic>.from(rawActivity as Map);
                  return ItineraryActivity(
                    title: activity['title'] as String? ?? '',
                    locationName: activity['locationName'] as String? ?? '',
                    notes: activity['notes'] as String? ?? '',
                  );
                })
                .toList(),
      );
    }).toList();
  }

  static String _dateLabel(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
