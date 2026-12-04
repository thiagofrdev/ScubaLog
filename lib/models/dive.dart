class Dive {
  final int id;
  final String location;
  final String date;
  final double maxDepthMeters;
  final int bottomTimeMinutes;

  final String? notes;
  final double? waterTempCelsius;
  final double? visibilityMeters;
  final String? gasType;
  final double? tankSizeLiters;
  final int? startPressureBar;
  final int? endPressureBar;
  final String? buddy;
  final String? equipment;
  final double? weightKg;
  final String? seaConditions;
  final String image;

  final int? ownerId;
  final String? diverName;

  Dive({
    required this.id,
    required this.location,
    required this.date,
    required this.maxDepthMeters,
    required this.bottomTimeMinutes,
    this.notes,
    this.waterTempCelsius,
    this.visibilityMeters,
    this.gasType,
    this.tankSizeLiters,
    this.startPressureBar,
    this.endPressureBar,
    this.buddy,
    this.equipment,
    this.weightKg,
    this.seaConditions,
    this.image = 'default_dive.jpg',
    this.ownerId,
    this.diverName,
  });

  factory Dive.fromJson(Map<String, dynamic> json) {
    return Dive(
      id: json['id'],
      location: json['location'],
      date: json['date'],
      maxDepthMeters: _toDouble(json['maxDepthMeters'])!,
      bottomTimeMinutes: json['bottomTimeMinutes'],
      notes: json['notes'],
      waterTempCelsius: _toDouble(json['waterTempCelsius']),
      visibilityMeters: _toDouble(json['visibilityMeters']),
      gasType: json['gasType'],
      tankSizeLiters: _toDouble(json['tankSizeLiters']),
      startPressureBar: json['startPressureBar'],
      endPressureBar: json['endPressureBar'],
      buddy: json['buddy'],
      equipment: json['equipment'],
      weightKg: _toDouble(json['weightKg']),
      seaConditions: json['seaConditions'],
      image: json['image'] ?? 'default_dive.jpg',
      ownerId: json['ownerId'],
      diverName: json['diverName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': location,
      'date': date,
      'maxDepthMeters': maxDepthMeters,
      'bottomTimeMinutes': bottomTimeMinutes,
      'notes': notes,
      'waterTempCelsius': waterTempCelsius,
      'visibilityMeters': visibilityMeters,
      'gasType': gasType,
      'tankSizeLiters': tankSizeLiters,
      'startPressureBar': startPressureBar,
      'endPressureBar': endPressureBar,
      'buddy': buddy,
      'equipment': equipment,
      'weightKg': weightKg,
      'seaConditions': seaConditions,
    };
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return (value as num).toDouble();
  }
}
