import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/driver_today_trips.dart';
import '../repositories/driver_repository.dart';

class GetTodayTrips implements UseCase<DriverTodayTrips, NoParams> {
  final DriverRepository repository;
  GetTodayTrips(this.repository);

  @override
  Future<Either<Failure, DriverTodayTrips>> call(NoParams params) {
    return repository.getTodayTrips();
  }
}
