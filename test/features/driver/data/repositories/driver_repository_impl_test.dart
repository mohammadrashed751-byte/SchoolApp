import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_app/core/error/failure.dart';
import 'package:flutter_app/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:flutter_app/features/driver/data/models/driver_today_trips_model.dart';
import 'package:flutter_app/features/driver/data/repositories/driver_repository_impl.dart';

class MockDriverRemoteDataSource extends Mock implements DriverRemoteDataSource {}

DioException _badResponse(String path, int statusCode, {Object? data}) {
  final requestOptions = RequestOptions(path: path);
  return DioException(
    requestOptions: requestOptions,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: requestOptions, statusCode: statusCode, data: data),
  );
}

void main() {
  late MockDriverRemoteDataSource remote;
  late DriverRepositoryImpl repository;

  setUp(() {
    remote = MockDriverRemoteDataSource();
    repository = DriverRepositoryImpl(remote);
  });

  test('success returns Right(DriverTodayTrips) with empty direction lists parsed as empty, not null',
      () async {
    when(() => remote.getTodayTrips()).thenAnswer(
      (_) async => DriverTodayTripsModel.fromJson({
        'serviceDate': '2026-12-02',
        'busId': '7',
        'morning': {'trips': []},
        'return': {'trips': []},
      }),
    );

    final result = await repository.getTodayTrips();

    result.fold(
      (_) => fail('expected a Right'),
      (data) {
        expect(data.busId, '7');
        expect(data.morning.trips, isEmpty);
        expect(data.returnTrips.trips, isEmpty);
      },
    );
  });

  test('404 with title Driver.NoBusAssigned maps to NoBusAssignedFailure', () async {
    when(() => remote.getTodayTrips()).thenThrow(
      _badResponse(
        '/api/v1/driver/today-trips',
        404,
        data: {'title': 'Driver.NoBusAssigned', 'detail': 'No bus assigned.', 'status': 404},
      ),
    );

    final result = await repository.getTodayTrips();

    result.fold(
      (failure) {
        expect(failure, isA<NoBusAssignedFailure>());
        expect(failure.message, 'No bus assigned.');
      },
      (_) => fail('expected a Left'),
    );
  });

  test('a 404 with a different title is a generic ServerFailure, not NoBusAssignedFailure',
      () async {
    when(() => remote.getTodayTrips()).thenThrow(
      _badResponse(
        '/api/v1/driver/today-trips',
        404,
        data: {'title': 'Some.OtherError', 'detail': 'Not found.', 'status': 404},
      ),
    );

    final result = await repository.getTodayTrips();

    result.fold(
      (failure) => expect(failure, isA<ServerFailure>()),
      (_) => fail('expected a Left'),
    );
  });

  test('connection timeout maps to NetworkFailure', () async {
    when(() => remote.getTodayTrips()).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/driver/today-trips'),
        type: DioExceptionType.connectionTimeout,
      ),
    );

    final result = await repository.getTodayTrips();

    result.fold(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (_) => fail('expected a Left'),
    );
  });
}
