import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/entities/route_eta.dart';
import '../../domain/entities/vehicle_position.dart';

class SupervisorMapView extends StatelessWidget {
  const SupervisorMapView({
    super.key,
    required this.vehiclePosition,
    required this.destination,
    this.routeEta,
    this.brakingEvents = const [],
  });

  final VehiclePosition? vehiclePosition;
  final LatLng destination;
  final RouteEta? routeEta;
  final List<BrakingEvent> brakingEvents;

  @override
  Widget build(BuildContext context) {
    final center = vehiclePosition != null
        ? LatLng(vehiclePosition!.latitude, vehiclePosition!.longitude)
        : destination;

    final polylinePoints = routeEta?.polylinePoints
            .map((p) => LatLng(p.latitude, p.longitude))
            .toList(growable: false) ??
        const <LatLng>[];

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.osmTileUrl,
          userAgentPackageName: 'com.traslado_autos_app.app',
        ),
        if (polylinePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: polylinePoints,
                color: const Color(0xFF4F3BF7),
                strokeWidth: 4.5,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: destination,
              width: 84,
              height: 82,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF181332),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Entrega',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F3BF7).withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F3BF7).withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4F3BF7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (vehiclePosition != null)
              Marker(
                point: LatLng(
                  vehiclePosition!.latitude,
                  vehiclePosition!.longitude,
                ),
                width: 44,
                height: 44,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF181332),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3D000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.directions_car_filled,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ...brakingEvents.map(
              (event) => Marker(
                point: LatLng(event.latitude, event.longitude),
                width: 28,
                height: 28,
                child: Container(
                  decoration: BoxDecoration(
                    color: event.isDangerous
                        ? const Color(0xFFC81E45)
                        : const Color(0xFFF59E0B),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
