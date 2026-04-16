enum SourceTripStatus {
  planning,
  traveling,
  archived;

  String get label {
    switch (this) {
      case SourceTripStatus.planning:
        return 'Planning';
      case SourceTripStatus.traveling:
        return 'Traveling';
      case SourceTripStatus.archived:
        return 'Archived';
    }
  }
}

enum SourceTransportType {
  train,
  limitedExpress,
  shinkansen,
  bus,
  car,
  walk,
  ferry,
  plane,
  taxi,
  bicycle,
  ropeway;

  String get label {
    switch (this) {
      case SourceTransportType.train:
        return 'Train';
      case SourceTransportType.limitedExpress:
        return 'Limited express';
      case SourceTransportType.shinkansen:
        return 'Shinkansen';
      case SourceTransportType.bus:
        return 'Bus';
      case SourceTransportType.car:
        return 'Car';
      case SourceTransportType.walk:
        return 'Walk';
      case SourceTransportType.ferry:
        return 'Ferry';
      case SourceTransportType.plane:
        return 'Plane';
      case SourceTransportType.taxi:
        return 'Taxi';
      case SourceTransportType.bicycle:
        return 'Bicycle';
      case SourceTransportType.ropeway:
        return 'Ropeway';
    }
  }
}

enum SourceExpenseCategory {
  transport,
  accommodation,
  activity,
  food,
  other;

  String get label {
    switch (this) {
      case SourceExpenseCategory.transport:
        return 'Transport';
      case SourceExpenseCategory.accommodation:
        return 'Accommodation';
      case SourceExpenseCategory.activity:
        return 'Activity';
      case SourceExpenseCategory.food:
        return 'Food';
      case SourceExpenseCategory.other:
        return 'Other';
    }
  }
}

class SourceTrip {
  const SourceTrip({
    required this.id,
    required this.title,
    required this.destination,
    required this.coverImage,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.members,
    required this.budget,
    required this.spots,
    required this.expenses,
  });

  final String id;
  final String title;
  final String destination;
  final String coverImage;
  final DateTime startDate;
  final DateTime endDate;
  final SourceTripStatus status;
  final SourceTripMembers members;
  final int budget;
  final List<SourceSpot> spots;
  final List<SourceExpense> expenses;

  int get dayCount => endDate.difference(startDate).inDays + 1;

  double get totalDistanceKm =>
      spots.fold<double>(0, (sum, spot) => sum + spot.distanceKm);

  int get totalSpent =>
      expenses.fold<int>(0, (sum, expense) => sum + expense.total);

  int get remainingBudget => budget - totalSpent;

  SourceTrip copyWith({SourceTripStatus? status}) {
    return SourceTrip(
      id: id,
      title: title,
      destination: destination,
      coverImage: coverImage,
      startDate: startDate,
      endDate: endDate,
      status: status ?? this.status,
      members: members,
      budget: budget,
      spots: spots,
      expenses: expenses,
    );
  }
}

class SourceTripMembers {
  const SourceTripMembers({required this.adults, required this.children});

  final int adults;
  final int children;

  int get total => adults + children;
}

class SourceSpot {
  const SourceSpot({
    required this.id,
    required this.name,
    required this.time,
    required this.endTime,
    required this.day,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.image,
    required this.notes,
    required this.transport,
    required this.distanceKm,
  });

  final String id;
  final String name;
  final String time;
  final String endTime;
  final int day;
  final String address;
  final double latitude;
  final double longitude;
  final String image;
  final String notes;
  final SourceTransportType transport;
  final double distanceKm;
}

class SourceExpense {
  const SourceExpense({
    required this.id,
    required this.category,
    required this.name,
    required this.adultPrice,
    required this.childPrice,
    required this.adultCount,
    required this.childCount,
  });

  final String id;
  final SourceExpenseCategory category;
  final String name;
  final int adultPrice;
  final int childPrice;
  final int adultCount;
  final int childCount;

  int get total => adultPrice * adultCount + childPrice * childCount;
}
