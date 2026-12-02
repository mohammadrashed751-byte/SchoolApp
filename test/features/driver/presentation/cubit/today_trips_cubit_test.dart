import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_app/core/error/failure.dart';
import 'package:flutter_app/features/driver/data/models/driver_today_trips_model.dart';
import 'package:flutter_app/features/driver/presentation/cubit/today_trips_cubit.dart';
import 'package:flutter_app/features/driver/presentation/state/today_trips_state.dart';

import '../pages/driver_test_mocks.dart';

void main() {
  late MockGetTodayTrips getTodayTrips;

  final trips = DriverTodayTripsModel.fromJson({
    'serviceDate': '2026-12-02',
    'busId': '7',
    'morning': {
      'trips': [
        {
          'tripNumber': 1,
          'departLocal': '06:30',
          'arriveLocal': '07:20',
          'studentCount': 1,
          'stops': [
            {'order': 1, 'studentId': '10', 'name': 'Sara Khaled', 'etaLocal': '06:40'},
          ],
          'routeGeometry': null,
        },
      ],
    },
    'return': {'trips': []},
  });

  setUpAll(registerDriverUseCaseFallbackValues);

  setUp(() {
    getTodayTrips = MockGetTodayTrips();
  });

  blocTest<TodayTripsCubit, TodayTripsState>(
    'load() success emits [Loading, Loaded(data)]',
    build: () => TodayTripsCubit(getTodayTripsUseCase: getTodayTrips),
    setUp: () => when(() => getTodayTrips(any())).thenAnswer((_) async => Right(trips)),
    act: (cubit) => cubit.load(),
    expect: () => [isA<TodayTripsLoading>(), isA<TodayTripsLoaded>()],
    verify: (cubit) {
      expect((cubit.state as TodayTripsLoaded).data.morning.trips, hasLength(1));
    },
  );

  blocTest<TodayTripsCubit, TodayTripsState>(
    'load() with NoBusAssignedFailure emits [Loading, NoBusAssigned], not a generic Error',
    build: () => TodayTripsCubit(getTodayTripsUseCase: getTodayTrips),
    setUp: () => when(() => getTodayTrips(any()))
        .thenAnswer((_) async => const Left(NoBusAssignedFailure('No bus today'))),
    act: (cubit) => cubit.load(),
    expect: () => [isA<TodayTripsLoading>(), isA<TodayTripsNoBusAssigned>()],
  );

  blocTest<TodayTripsCubit, TodayTripsState>(
    'load() with any other failure emits [Loading, Error(message)]',
    build: () => TodayTripsCubit(getTodayTripsUseCase: getTodayTrips),
    setUp: () => when(() => getTodayTrips(any()))
        .thenAnswer((_) async => const Left(NetworkFailure('offline'))),
    act: (cubit) => cubit.load(),
    expect: () => [isA<TodayTripsLoading>(), isA<TodayTripsError>()],
    verify: (cubit) {
      expect((cubit.state as TodayTripsError).message, 'offline');
    },
  );
}
