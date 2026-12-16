import '../entities/vehicle_position.dart';
import '../repositories/tracking_repository.dart';

/// Sends the current [VehiclePosition] to the remote tracking backend.
class SendPositionUseCase {
  const SendPositionUseCase(this._trackingRepository);

  final TrackingRepository _trackingRepository;

  Future<void> call(VehiclePosition position) {
    return _trackingRepository.sendPosition(position);
  }
}
