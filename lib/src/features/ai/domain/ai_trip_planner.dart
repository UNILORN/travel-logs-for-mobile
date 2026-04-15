import '../../itineraries/domain/itinerary_models.dart';

class AiPlanRequest {
  const AiPlanRequest({
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.travelStyle,
    required this.companions,
    required this.budgetLevel,
    required this.notes,
  });

  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String travelStyle;
  final String companions;
  final String budgetLevel;
  final String notes;
}

class AiPlanDraft {
  const AiPlanDraft({
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.generatedJson,
  });

  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final List<ItineraryDay> days;
  final Map<String, dynamic> generatedJson;
}

abstract class AiTripPlanner {
  Future<AiPlanDraft> generatePlan(AiPlanRequest request);
}
