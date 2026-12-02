import '../../domain/entities/driver_stop.dart';

/// Tracks which stop in a trip is currently the driver's target. This is
/// session-only (never persisted): reopening the trip after leaving starts
/// back at the first stop, which is an accepted tradeoff for this phase.
class TripProgressState {
  final List<DriverStop> stops;
  final int currentIndex;

  const TripProgressState({required this.stops, required this.currentIndex});

  factory TripProgressState.start(List<DriverStop> stops) =>
      TripProgressState(stops: stops, currentIndex: 0);

  bool get isFinished => currentIndex >= stops.length;

  DriverStop? get currentStop => isFinished ? null : stops[currentIndex];

  /// 1-based position for display, e.g. "Stop 3 of 9".
  String get progressLabel =>
      isFinished ? 'All ${stops.length} stops done' : 'Stop ${currentIndex + 1} of ${stops.length}';

  TripProgressState advanced() =>
      TripProgressState(stops: stops, currentIndex: currentIndex + 1);
}
