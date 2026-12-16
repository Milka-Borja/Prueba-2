import 'package:geolocator/geolocator.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/vehicle_position.dart';

/// Envuelve [Geolocator] para solicitar permisos y obtener la ubicación GPS.
class LocationDatasource {
  static const String permissionRationale =
      'Se requiere permiso de ubicación para enviar la posición del vehículo '
      'en tiempo real al supervisor durante el traslado.';

  Future<void> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationFailure(
        'El servicio de ubicación está desactivado. $permissionRationale',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationFailure(
          'Permiso de ubicación denegado. $permissionRationale',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'Permiso de ubicación denegado permanentemente. $permissionRationale',
      );
    }
  }

  Future<VehiclePosition> getCurrentPosition({
    required String vehicleId,
    required String tripId,
  }) async {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return VehiclePosition(
      vehicleId: vehicleId,
      tripId: tripId,
      latitude: pos.latitude,
      longitude: pos.longitude,
      speedKmh: pos.speed < 0 ? 0.0 : pos.speed * 3.6,
      heading: pos.heading < 0 ? 0.0 : pos.heading,
      timestamp: pos.timestamp,
    );
  }

  Stream<VehiclePosition> watchPosition({
    required String vehicleId,
    required String tripId,
  }) {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    return Geolocator.getPositionStream(locationSettings: settings).map(
      (pos) => VehiclePosition(
        vehicleId: vehicleId,
        tripId: tripId,
        latitude: pos.latitude,
        longitude: pos.longitude,
        speedKmh: pos.speed < 0 ? 0.0 : pos.speed * 3.6,
        heading: pos.heading < 0 ? 0.0 : pos.heading,
        timestamp: pos.timestamp,
      ),
    );
  }
}
