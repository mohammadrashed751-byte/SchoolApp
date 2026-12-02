import '../../domain/entities/driver_trip.dart';
import 'driver_stop_model.dart';
import 'trip_route_point_model.dart';

class DriverTripModel extends DriverTrip {
  const DriverTripModel({
    required super.tripNumber,
    required super.departLocal,
    required super.arriveLocal,
    required super.studentCount,
    required super.stops,
    required super.routeGeometry,
  });

  factory DriverTripModel.fromJson(Map<String, dynamic> json) {
    final stopsJson = json['stops'] as List<dynamic>? ?? const [];
    final geometryJson = json['routeGeometry'] as List<dynamic>?;

    return DriverTripModel(
      tripNumber: json['tripNumber'] as int,
      departLocal: json['departLocal'] as String,
      arriveLocal: json['arriveLocal'] as String,
      studentCount: json['studentCount'] as int,
      stops: stopsJson
          .map((stop) => DriverStopModel.fromJson(stop as Map<String, dynamic>))
          .toList(),
      routeGeometry: geometryJson == null || geometryJson.isEmpty
          ? null
          : geometryJson
              .map((point) => TripRoutePointModel.fromJson(point as Map<String, dynamic>))
              .toList(),
    );
  }
}
