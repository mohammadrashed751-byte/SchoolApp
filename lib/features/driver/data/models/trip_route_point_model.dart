import '../../domain/entities/trip_route_point.dart';

class TripRoutePointModel extends TripRoutePoint {
  const TripRoutePointModel({required super.lat, required super.lng});

  factory TripRoutePointModel.fromJson(Map<String, dynamic> json) => TripRoutePointModel(
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );
}
