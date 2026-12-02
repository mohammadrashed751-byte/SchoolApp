import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/driver_today_trips.dart';

abstract class DriverRepository {
  Future<Either<Failure, DriverTodayTrips>> getTodayTrips();
}
