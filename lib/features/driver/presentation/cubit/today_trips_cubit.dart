import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_today_trips.dart';
import '../state/today_trips_state.dart';

class TodayTripsCubit extends Cubit<TodayTripsState> {
  final GetTodayTrips getTodayTripsUseCase;

  TodayTripsCubit({required this.getTodayTripsUseCase}) : super(TodayTripsLoading());

  Future<void> load() async {
    emit(TodayTripsLoading());
    final result = await getTodayTripsUseCase(NoParams());
    result.fold(
      (failure) => emit(
        failure is NoBusAssignedFailure
            ? TodayTripsNoBusAssigned()
            : TodayTripsError(failure.message),
      ),
      (data) => emit(TodayTripsLoaded(data)),
    );
  }
}
