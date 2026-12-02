import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/driver_direction_trips.dart';
import '../cubit/today_trips_cubit.dart';
import '../state/today_trips_state.dart';
import 'trip_page.dart';

/// Driver's landing page: today's Morning/Return trips. [TodayTripsCubit] is
/// provided here per visit (same convention as `/parent`'s gate cubit),
/// created through get_it in the router rather than reached for directly.
class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  @override
  void initState() {
    super.initState();
    context.read<TodayTripsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Today'),
          bottom: const TabBar(tabs: [Tab(text: 'Morning'), Tab(text: 'Return')]),
          actions: [
            IconButton(
              key: const Key('logoutButton'),
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<TodayTripsCubit, TodayTripsState>(
            builder: (context, state) {
              if (state is TodayTripsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is TodayTripsNoBusAssigned) {
                return const _InfoState(
                  key: Key('noBusAssignedText'),
                  icon: Icons.directions_bus_outlined,
                  message: 'You have no bus assigned today.',
                );
              }
              if (state is TodayTripsError) {
                return _InfoState(
                  key: const Key('todayTripsErrorText'),
                  icon: Icons.error_outline,
                  message: state.message,
                  isError: true,
                  onRetry: () => context.read<TodayTripsCubit>().load(),
                );
              }
              if (state is TodayTripsLoaded) {
                return TabBarView(
                  children: [
                    _DirectionTab(direction: state.data.morning),
                    _DirectionTab(direction: state.data.returnTrips),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _DirectionTab extends StatelessWidget {
  final DriverDirectionTrips direction;
  const _DirectionTab({required this.direction});

  @override
  Widget build(BuildContext context) {
    if (direction.trips.isEmpty) {
      return const _InfoState(
        key: Key('noTripsYetText'),
        icon: Icons.event_busy_outlined,
        message: 'No trips planned yet for this direction.',
      );
    }
    if (direction.trips.length == 1) {
      return TripPage(trip: direction.trips.first);
    }
    return ListView.separated(
      key: const Key('tripSelectorList'),
      padding: EdgeInsets.all(responsiveWidth(context, 16)),
      itemCount: direction.trips.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final trip = direction.trips[index];
        return Card(
          child: ListTile(
            key: Key('tripOption_${trip.tripNumber}'),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Text('${trip.tripNumber}', style: const TextStyle(color: Colors.white)),
            ),
            title: Text('Trip ${trip.tripNumber} of ${direction.trips.length}'),
            subtitle: Text('${trip.departLocal} – ${trip.arriveLocal}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TripPage(trip: trip)),
            ),
          ),
        );
      },
    );
  }
}

class _InfoState extends StatelessWidget {
  final IconData icon;
  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  const _InfoState({
    super.key,
    required this.icon,
    required this.message,
    this.isError = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(responsiveWidth(context, 28)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: responsiveWidth(context, 56), color: isError ? AppColors.error : AppColors.textSecondary),
            SizedBox(height: responsiveHeight(context, 16)),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (onRetry != null) ...[
              SizedBox(height: responsiveHeight(context, 20)),
              ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
