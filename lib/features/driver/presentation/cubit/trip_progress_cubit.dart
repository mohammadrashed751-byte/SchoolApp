import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/driver_stop.dart';
import '../state/trip_progress_state.dart';

class TripProgressCubit extends Cubit<TripProgressState> {
  TripProgressCubit(List<DriverStop> stops) : super(TripProgressState.start(stops));

  /// Marks the current stop as handled ("Picked up" / "Done") and moves on
  /// to the next one, if any.
  void markCurrentDoneAndAdvance() {
    if (state.isFinished) return;
    emit(state.advanced());
  }
}
