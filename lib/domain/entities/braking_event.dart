/// Severity level of a harsh braking event.
enum BrakingSeverity { moderate, severe }

/// Represents a detected harsh braking event.
class BrakingEvent {
  const BrakingEvent({
    required this.id,
    required this.vehicleId,
    required this.decelerationMs2,
    required this.latitude,
    required this.longitude,
    required this.severity,
    required this.timestamp,
    this.isSimulated = false,
    this.isDangerous = false,
  });

  final String id;
  final String vehicleId;
  final double decelerationMs2;
  final double latitude;
  final double longitude;
  final BrakingSeverity severity;
  final DateTime timestamp;
  final bool isSimulated;
  final bool isDangerous;
}
