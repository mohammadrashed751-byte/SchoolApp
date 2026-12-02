import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/driver_today_trips.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_remote_data_source.dart';

/// DioException -> Failure mapping mirrors ParentRepositoryImpl's pattern,
/// with one addition: a 404 whose body title is "Driver.NoBusAssigned" maps
/// to [NoBusAssignedFailure] instead of a generic [ServerFailure], so the UI
/// can tell "no bus assigned" apart from "no trips planned yet" (which is
/// just an empty list, not an error at all).
class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSource remoteDataSource;
  DriverRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, DriverTodayTrips>> getTodayTrips() async {
    try {
      final trips = await remoteDataSource.getTodayTrips();
      return Right(trips);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    }
  }

  Failure _mapDioExceptionToFailure(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkFailure(e.message ?? 'Network error');
      default:
        break;
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    final title = data is Map ? data['title'] as String? : null;
    final message = _extractMessage(e) ?? 'Unknown server error';

    if (statusCode == 404 && title == 'Driver.NoBusAssigned') {
      return NoBusAssignedFailure(message);
    }
    if (statusCode == 401) {
      return UnauthorizedFailure(message);
    }
    return ServerFailure(message);
  }

  String? _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final detail = data['detail'];
      if (detail is String && detail.isNotEmpty) return detail;

      final title = data['title'];
      if (title is String && title.isNotEmpty) return title;
    }
    return e.message;
  }
}
