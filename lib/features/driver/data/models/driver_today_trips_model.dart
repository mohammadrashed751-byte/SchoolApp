import '../../domain/entities/driver_today_trips.dart';
import 'driver_direction_trips_model.dart';

class DriverTodayTripsModel extends DriverTodayTrips {
  const DriverTodayTripsModel({
    required super.serviceDate,
    required super.busId,
    required super.morning,
    required super.returnTrips,
  });

  factory DriverTodayTripsModel.fromJson(Map<String, dynamic> json) {
    return DriverTodayTripsModel(
      serviceDate: DateTime.parse(json['serviceDate'] as String),
      busId: json['busId'].toString(),
      morning: DriverDirectionTripsModel.fromJson(
        json['morning'] as Map<String, dynamic>? ?? const {},
      ),
      returnTrips: DriverDirectionTripsModel.fromJson(
        json['return'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}
