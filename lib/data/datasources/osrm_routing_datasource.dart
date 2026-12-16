import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/route_eta.dart';

/// Queries the OSRM HTTP API for route geometry, distance, and duration.
class OsrmRoutingDatasource {
  OsrmRoutingDatasource({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<RouteEta> fetchRouteEta({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.osrmBaseUrl}/route/v1/driving/'
      '$originLng,$originLat;$destinationLng,$destinationLat'
      '?overview=full&geometries=geojson',
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw RoutingFailure(
        'OSRM respondió con estado ${response.statusCode}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = json['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw const RoutingFailure('No se encontró una ruta disponible.');
    }

    final firstRoute = routes.first as Map<String, dynamic>;
    final distance = (firstRoute['distance'] as num).toDouble();
    final duration = (firstRoute['duration'] as num).toDouble();
    final geometry = firstRoute['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List<dynamic>;

    final points = coordinates
        .map((coord) {
          final pair = coord as List<dynamic>;
          return (
            latitude: (pair[1] as num).toDouble(),
            longitude: (pair[0] as num).toDouble(),
          );
        })
        .toList(growable: false);

    return RouteEta(
      distanceMeters: distance,
      durationSeconds: duration,
      polylinePoints: points,
    );
  }
}
