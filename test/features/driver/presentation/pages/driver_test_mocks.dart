import 'package:mocktail/mocktail.dart';

import 'package:flutter_app/core/usecase/usecase.dart';
import 'package:flutter_app/features/driver/domain/usecases/get_today_trips.dart';
import 'package:flutter_app/features/driver/presentation/cubit/today_trips_cubit.dart';

class MockGetTodayTrips extends Mock implements GetTodayTrips {}

void registerDriverUseCaseFallbackValues() {
  registerFallbackValue(NoParams());
}

TodayTripsCubit buildTestTodayTripsCubit(MockGetTodayTrips getTodayTrips) {
  return TodayTripsCubit(getTodayTripsUseCase: getTodayTrips);
}
