import '../../domain/entities/driver_today_trips.dart';

sealed class TodayTripsState {}

final class TodayTripsLoading extends TodayTripsState {}

final class TodayTripsLoaded extends TodayTripsState {
  final DriverTodayTrips data;
  TodayTripsLoaded(this.data);
}

/// Distinct from an empty `trips` list in [TodayTripsLoaded]: this means the
/// driver has no bus assigned at all today, not just no trips planned yet.
final class TodayTripsNoBusAssigned extends TodayTripsState {}

final class TodayTripsError extends TodayTripsState {
  final String message;
  TodayTripsError(this.message);
}
