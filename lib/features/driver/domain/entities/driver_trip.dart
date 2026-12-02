import 'package:equatable/equatable.dart';

import 'driver_stop.dart';
import 'trip_route_point.dart';

class DriverTrip extends Equatable {
  final int tripNumber;
  final String departLocal;
  final String arriveLocal;
  final int studentCount;
  final List<DriverStop> stops;
  final List<TripRoutePoint>? routeGeometry;

  const DriverTrip({
    required this.tripNumber,
    required this.departLocal,
    required this.arriveLocal,
    required this.studentCount,
    required this.stops,
    required this.routeGeometry,
  });

  @override
  List<Object?> get props => [
        tripNumber,
        departLocal,
        arriveLocal,
        studentCount,
        stops,
        routeGeometry,
      ];
}
