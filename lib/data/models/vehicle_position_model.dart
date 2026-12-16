import '../../core/constants/app_constants.dart';
import '../../domain/entities/vehicle_position.dart';

class VehiclePositionModel extends VehiclePosition {
  const VehiclePositionModel({
    required super.vehicleId,
    required super.tripId,
    required super.latitude,
    required super.longitude,
    required super.speedKmh,
    required super.heading,
    required super.timestamp,
  });

  factory VehiclePositionModel.fromEntity(VehiclePosition entity) {
    return VehiclePositionModel(
      vehicleId: entity.vehicleId,
      tripId: entity.tripId,
      latitude: entity.latitude,
      longitude: entity.longitude,
      speedKmh: entity.speedKmh,
      heading: entity.heading,
      timestamp: entity.timestamp,
    );
  }

  factory VehiclePositionModel.fromJson(Map<String, dynamic> json) {
    final rawDate =
        (json['recorded_at'] ?? json['timestamp'] ?? json['created_at'])
            as String?;
    return VehiclePositionModel(
      vehicleId: json['vehicle_id'] as String? ?? AppConstants.driverCode,
      tripId: json['trip_id'] as String? ?? AppConstants.tripId,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speedKmh: (json['speed_kmh'] as num?)?.toDouble() ?? 0.0,
      heading: (json['heading'] as num?)?.toDouble() ?? 0.0,
      timestamp: rawDate != null ? DateTime.parse(rawDate) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trip_id': tripId,
      'latitude': latitude,
      'longitude': longitude,
      'recorded_at': timestamp.toUtc().toIso8601String(),
    };
  }
}
