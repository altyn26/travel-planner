class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.notes,
    required this.rating,
    required this.status,
  });

  final String id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String notes;
  final int rating;
  final String status;

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      countryCode: json['countryCode'] as String,
      countryName: json['countryName'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      budget: (json['budget'] as num).toDouble(),
      notes: json['notes'] as String,
      rating: (json['rating'] as num).toInt(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status,
  };

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    String? status,
  }) {
    return Trip(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      countryName: countryName ?? this.countryName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      status: status ?? this.status,
    );
  }

  int get durationDays => endDate.difference(startDate).inDays;
}
