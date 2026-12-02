import 'package:equatable/equatable.dart';

class TripRoutePoint extends Equatable {
  final double lat;
  final double lng;

  const TripRoutePoint({required this.lat, required this.lng});

  @override
  List<Object?> get props => [lat, lng];
}
