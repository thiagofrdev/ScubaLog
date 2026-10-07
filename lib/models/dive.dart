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
  final String image; // file name inside assets/images/

  // Metadata
  final int? ownerId; // null for public dives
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

  factory Dive.fromJson(Map<String, dynamic> json, {int? ownerId}) {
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
      ownerId: ownerId,
      diverName: json['diverName'],
    );
  }

  // In JSON, "27" is read as int and "27.5" as double, so we convert both.
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return (value as num).toDouble();
  }

  /// Date as "14/03/2026" (formatted by hand, without the intl package).
  String get formattedDate {
    final parts = date.split('-'); // [yyyy, MM, dd]
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

/// Shows "18" instead of "18.0", and "28,5" (Brazilian decimal comma).
String formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(1).replaceAll('.', ',');
}
