import '../../domain/entities/route_eta.dart';
import '../../domain/repositories/routing_repository.dart';
import '../datasources/osrm_routing_datasource.dart';

class RoutingRepositoryImpl implements RoutingRepository {
  RoutingRepositoryImpl(this._osrmDatasource);

  final OsrmRoutingDatasource _osrmDatasource;

  @override
  Future<RouteEta> getRouteEta({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) {
    return _osrmDatasource.fetchRouteEta(
      originLat: originLat,
      originLng: originLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
    );
  }
}
