import '../../domain/entities/driver_stop.dart';
import 'trip_route_point_model.dart';

class DriverStopModel extends DriverStop {
  const DriverStopModel({
    required super.order,
    required super.studentId,
    required super.name,
    required super.etaLocal,
    required super.location,
  });

  /// The documented API contract does not include per-stop coordinates
  /// (only the trip-level `routeGeometry` polyline). `lat`/`lng` are read
  /// defensively in case the backend adds them later; when absent,
  /// [location] stays null and the map falls back to the route polyline
  /// without per-stop markers.
  factory DriverStopModel.fromJson(Map<String, dynamic> json) {
    final lat = json['lat'];
    final lng = json['lng'];
    return DriverStopModel(
      order: json['order'] as int,
      studentId: json['studentId'].toString(),
      name: json['name'] as String?,
      etaLocal: json['etaLocal'] as String,
      location: (lat is num && lng is num)
          ? TripRoutePointModel(lat: lat.toDouble(), lng: lng.toDouble())
          : null,
    );
  }
}
