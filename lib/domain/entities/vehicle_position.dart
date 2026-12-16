/// Representa la posición GPS y velocidad de un vehículo en un traslado.
class VehiclePosition {
  const VehiclePosition({
    required this.vehicleId,
    required this.tripId,
    required this.latitude,
    required this.longitude,
    required this.speedKmh,
    required this.heading,
    required this.timestamp,
  });

  final String vehicleId;
  final String tripId;
  final double latitude;
  final double longitude;
  final double speedKmh;
  final double heading;
  final DateTime timestamp;
}
