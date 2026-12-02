import '../../domain/entities/driver_direction_trips.dart';
import 'driver_trip_model.dart';

class DriverDirectionTripsModel extends DriverDirectionTrips {
  const DriverDirectionTripsModel({required super.trips});

  factory DriverDirectionTripsModel.fromJson(Map<String, dynamic> json) {
    final tripsJson = json['trips'] as List<dynamic>? ?? const [];
    return DriverDirectionTripsModel(
      trips: tripsJson
          .map((trip) => DriverTripModel.fromJson(trip as Map<String, dynamic>))
          .toList(),
    );
  }
}
