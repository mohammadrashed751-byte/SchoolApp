import 'package:equatable/equatable.dart';

import 'trip_route_point.dart';

class DriverStop extends Equatable {
  final int order;
  final String studentId;
  final String? name;
  final String etaLocal;
  final TripRoutePoint? location;

  const DriverStop({
    required this.order,
    required this.studentId,
    required this.name,
    required this.etaLocal,
    required this.location,
  });

  /// Falls back to a generic label when the backend sent a null name.
  String get displayName => name ?? 'Student #$studentId';

  @override
  List<Object?> get props => [order, studentId, name, etaLocal, location];
}
