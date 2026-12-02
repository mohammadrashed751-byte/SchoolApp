import 'package:equatable/equatable.dart';

import 'driver_direction_trips.dart';

class DriverTodayTrips extends Equatable {
  final DateTime serviceDate;
  final String busId;
  final DriverDirectionTrips morning;
  final DriverDirectionTrips returnTrips;

  const DriverTodayTrips({
    required this.serviceDate,
    required this.busId,
    required this.morning,
    required this.returnTrips,
  });

  @override
  List<Object?> get props => [serviceDate, busId, morning, returnTrips];
}
