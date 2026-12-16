import '../entities/route_eta.dart';

/// Contract for calculating route geometry and ETA between two coordinates.
abstract class RoutingRepository {
  Future<RouteEta> getRouteEta({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  });
}
