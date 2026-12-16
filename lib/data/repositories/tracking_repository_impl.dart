import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/location_datasource.dart';
import '../datasources/supabase_datasource.dart';
import '../models/vehicle_position_model.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  TrackingRepositoryImpl({
    required LocationDatasource locationDatasource,
    required SupabaseDatasource supabaseDatasource,
  })  : _locationDatasource = locationDatasource,
        _supabaseDatasource = supabaseDatasource;

  final LocationDatasource _locationDatasource;
  final SupabaseDatasource _supabaseDatasource;

  @override
  Future<void> requestLocationPermission() {
    return _locationDatasource.ensurePermission();
  }

  @override
  Future<VehiclePosition> getCurrentLocalPosition({
    required String vehicleId,
    required String tripId,
  }) {
    return _locationDatasource.getCurrentPosition(
      vehicleId: vehicleId,
      tripId: tripId,
    );
  }

  @override
  Stream<VehiclePosition> watchLocalPosition({
    required String vehicleId,
    required String tripId,
  }) async* {
    await _locationDatasource.ensurePermission();
    yield* _locationDatasource.watchPosition(
      vehicleId: vehicleId,
      tripId: tripId,
    );
  }

  @override
  Future<void> sendPosition(VehiclePosition position) {
    return _supabaseDatasource.upsertVehiclePosition(
      VehiclePositionModel.fromEntity(position),
    );
  }

  @override
  Stream<VehiclePosition> watchRemotePositions(String tripId) {
    return _supabaseDatasource
        .streamVehiclePositions(tripId)
        .where((list) => list.isNotEmpty)
        .map((list) => list.first);
  }
}
