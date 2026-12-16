import '../entities/vehicle_position.dart';

/// Contrato para rastreo GPS del vehículo y transmisión de posiciones.
abstract class TrackingRepository {
  Future<void> requestLocationPermission();

  Future<VehiclePosition> getCurrentLocalPosition({
    required String vehicleId,
    required String tripId,
  });

  Stream<VehiclePosition> watchLocalPosition({
    required String vehicleId,
    required String tripId,
  });

  Future<void> sendPosition(VehiclePosition position);

  Stream<VehiclePosition> watchRemotePositions(String tripId);
}
