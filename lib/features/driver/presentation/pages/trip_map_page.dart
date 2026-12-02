import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/driver_stop.dart';
import '../../domain/entities/driver_trip.dart';

/// "See everything" view for one trip: every stop as a numbered marker plus
/// the backend's road-following polyline, when it has one. Stops without a
/// known location (the documented API doesn't send per-stop coordinates,
/// only the trip-level route) are skipped as markers rather than guessed at.
class TripMapPage extends StatelessWidget {
  final DriverTrip trip;

  /// The stop currently targeted by phase 2's navigation flow, if this map
  /// was opened from there — highlighted in a different color. Null (e.g.
  /// opened straight from the trip screen) just draws all stops the same.
  final DriverStop? activeStop;

  const TripMapPage({super.key, required this.trip, this.activeStop});

  @override
  Widget build(BuildContext context) {
    final stopsWithLocation = trip.stops.where((s) => s.location != null).toList();

    final markers = <Marker>{
      for (final stop in stopsWithLocation)
        Marker(
          markerId: MarkerId('stop_${stop.studentId}_${stop.order}'),
          position: LatLng(stop.location!.lat, stop.location!.lng),
          infoWindow: InfoWindow(title: '${stop.order}. ${stop.displayName}', snippet: stop.etaLocal),
          icon: activeStop != null && stop == activeStop
              ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure)
              : BitmapDescriptor.defaultMarker,
        ),
    };

    final polylines = <Polyline>{};
    final geometry = trip.routeGeometry;
    if (geometry != null && geometry.length >= 2) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: geometry.map((p) => LatLng(p.lat, p.lng)).toList(),
          color: Colors.blue,
          width: 4,
        ),
      );
    } else if (stopsWithLocation.length >= 2) {
      // No backend geometry — fall back to a plain straight line between
      // the stops we do have coordinates for, rather than showing nothing.
      polylines.add(
        Polyline(
          polylineId: const PolylineId('straight_line_fallback'),
          points: stopsWithLocation
              .map((s) => LatLng(s.location!.lat, s.location!.lng))
              .toList(),
          color: Colors.blueGrey,
          width: 2,
          patterns: [PatternItem.dash(12), PatternItem.gap(8)],
        ),
      );
    }

    final boundsPoints = [
      if (geometry != null) ...geometry.map((p) => LatLng(p.lat, p.lng)),
      ...stopsWithLocation.map((s) => LatLng(s.location!.lat, s.location!.lng)),
    ];

    return Scaffold(
      appBar: AppBar(title: Text('Trip ${trip.tripNumber} route')),
      body: boundsPoints.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No location data available for this trip yet.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : GoogleMap(
              initialCameraPosition: CameraPosition(target: boundsPoints.first, zoom: 13),
              markers: markers,
              polylines: polylines,
              onMapCreated: (controller) {
                final bounds = _boundsFor(boundsPoints);
                if (bounds != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 48));
                  });
                }
              },
            ),
    );
  }
}

LatLngBounds? _boundsFor(List<LatLng> points) {
  if (points.isEmpty) return null;
  var minLat = points.first.latitude;
  var maxLat = points.first.latitude;
  var minLng = points.first.longitude;
  var maxLng = points.first.longitude;
  for (final p in points) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLng = math.min(minLng, p.longitude);
    maxLng = math.max(maxLng, p.longitude);
  }
  return LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng));
}
