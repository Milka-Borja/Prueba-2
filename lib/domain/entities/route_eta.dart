/// Represents the estimated time of arrival and distance from OSRM routing.
class RouteEta {
  const RouteEta({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.polylinePoints,
  });

  final double distanceMeters;
  final double durationSeconds;
  final List<({double latitude, double longitude})> polylinePoints;

  double get distanceKm => distanceMeters / 1000.0;
  Duration get duration => Duration(seconds: durationSeconds.round());
}
