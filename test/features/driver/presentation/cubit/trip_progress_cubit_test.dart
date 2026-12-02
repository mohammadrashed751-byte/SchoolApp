import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/features/driver/domain/entities/driver_stop.dart';
import 'package:flutter_app/features/driver/presentation/cubit/trip_progress_cubit.dart';
import 'package:flutter_app/features/driver/presentation/state/trip_progress_state.dart';

void main() {
  final stops = [
    const DriverStop(order: 1, studentId: '10', name: 'Sara', etaLocal: '06:40', location: null),
    const DriverStop(order: 2, studentId: '11', name: null, etaLocal: '06:45', location: null),
  ];

  test('starts at the first stop with the right progress label', () {
    final cubit = TripProgressCubit(stops);
    expect(cubit.state.currentStop, stops[0]);
    expect(cubit.state.progressLabel, 'Stop 1 of 2');
    expect(cubit.state.isFinished, isFalse);
  });

  test('a stop with a null name falls back to a generic label', () {
    expect(stops[1].displayName, 'Student #11');
  });

  blocTest<TripProgressCubit, TripProgressState>(
    'marking stops done advances through all of them, then finishes',
    build: () => TripProgressCubit(stops),
    act: (cubit) {
      cubit.markCurrentDoneAndAdvance();
      cubit.markCurrentDoneAndAdvance();
    },
    verify: (cubit) {
      expect(cubit.state.isFinished, isTrue);
      expect(cubit.state.currentStop, isNull);
      expect(cubit.state.progressLabel, 'All 2 stops done');
    },
  );

  blocTest<TripProgressCubit, TripProgressState>(
    'marking done after already finished is a no-op (never advances past the end)',
    build: () => TripProgressCubit(stops),
    seed: () => TripProgressState(stops: stops, currentIndex: stops.length),
    act: (cubit) => cubit.markCurrentDoneAndAdvance(),
    expect: () => <TripProgressState>[],
  );
}
