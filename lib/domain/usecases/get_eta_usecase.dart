import '../entities/route_eta.dart';
import '../repositories/routing_repository.dart';

/// Fetches the estimated time of arrival and route polyline between two points.
class GetEtaUseCase {
  const GetEtaUseCase(this._routingRepository);

  final RoutingRepository _routingRepository;

  Future<RouteEta> call({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) {
    return _routingRepository.getRouteEta(
      originLat: originLat,
      originLng: originLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
    );
  }
}
