/// A single entry of the dive logbook.
class Dive {
  // Required fields
  final int id;
  final String location;
  final String date; // ISO format: yyyy-MM-dd
  final double maxDepthMeters;
  final int bottomTimeMinutes;

  // Optional fields (null when the diver did not fill them)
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
  final String image; // file name of the photo, served by the back-end

  // Metadata
  final int? ownerId; // id of the user who owns it; null for public dives
  final String? diverName; // only for public dives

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

  /// Reads a dive sent by the dives service.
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

  /// Fields sent to the dives service when a dive is created or edited.
  /// The id, owner and photo are not here: the id goes in the URL and the
  /// owner and the photo are not changed by the form.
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

  // In JSON, "27" is read as int and "27.5" as double, so we convert both.
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return (value as num).toDouble();
  }
}
