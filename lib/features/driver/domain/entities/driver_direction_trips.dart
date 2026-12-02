import 'package:equatable/equatable.dart';

import 'driver_trip.dart';

class DriverDirectionTrips extends Equatable {
  final List<DriverTrip> trips;

  const DriverDirectionTrips({required this.trips});

  @override
  List<Object?> get props => [trips];
}
