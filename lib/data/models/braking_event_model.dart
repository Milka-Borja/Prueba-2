import '../../core/constants/app_constants.dart';
import '../../domain/entities/braking_event.dart';

class BrakingEventModel extends BrakingEvent {
  const BrakingEventModel({
    required super.id,
    required super.vehicleId,
    required super.decelerationMs2,
    required super.latitude,
    required super.longitude,
    required super.severity,
    required super.timestamp,
    super.isSimulated,
    super.isDangerous,
  });

  factory BrakingEventModel.fromEntity(BrakingEvent entity) {
    return BrakingEventModel(
      id: entity.id,
      vehicleId: entity.vehicleId,
      decelerationMs2: entity.decelerationMs2,
      latitude: entity.latitude,
      longitude: entity.longitude,
      severity: entity.severity,
      timestamp: entity.timestamp,
      isSimulated: entity.isSimulated,
      isDangerous: entity.isDangerous,
    );
  }

  factory BrakingEventModel.fromJson(Map<String, dynamic> json) {
    final rawDecel =
        (json['deceleration_value'] ?? json['deceleration_ms2']) as num;
    final decel = rawDecel.toDouble();
    final severityName = json['severity'] as String?;
    final severity = severityName != null
        ? BrakingSeverity.values.firstWhere(
            (value) => value.name == severityName,
            orElse: () => BrakingSeverity.moderate,
          )
        : (decel >= AppConstants.harshBrakingThresholdMs2 * 1.5
              ? BrakingSeverity.severe
              : BrakingSeverity.moderate);

    final rawDate = (json['detected_at'] ?? json['timestamp']) as String?;

    return BrakingEventModel(
      id: json['id'].toString(),
      vehicleId: json['vehicle_id'] as String? ?? AppConstants.driverCode,
      decelerationMs2: decel,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      severity: severity,
      timestamp: rawDate != null ? DateTime.parse(rawDate) : DateTime.now(),
      isSimulated: json['is_simulated'] as bool? ?? false,
      isDangerous: json['is_dangerous'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson({String? tripId}) {
    return {
      'trip_id': ?tripId,
      'deceleration_value': decelerationMs2,
      'is_simulated': isSimulated,
      'is_dangerous': isDangerous,
      'latitude': latitude,
      'longitude': longitude,
      'detected_at': timestamp.toUtc().toIso8601String(),
    };
  }
}
