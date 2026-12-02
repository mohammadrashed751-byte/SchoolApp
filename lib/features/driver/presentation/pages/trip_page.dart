import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../domain/entities/driver_stop.dart';
import '../../domain/entities/driver_trip.dart';
import '../cubit/trip_progress_cubit.dart';
import '../state/trip_progress_state.dart';
import 'trip_map_page.dart';

/// One trip: header, the ordered "who's on this bus" list, and the phase 2
/// stop-by-stop navigation flow. [TripProgressCubit] is created here (plain
/// local state, no repository involved) rather than through get_it, scoped
/// to this page's lifetime like [ParentGateCubit] is scoped to `/parent`.
class TripPage extends StatelessWidget {
  final DriverTrip trip;

  const TripPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripProgressCubit(trip.stops),
      child: Scaffold(
        appBar: AppBar(title: Text('Trip ${trip.tripNumber}')),
        body: SafeArea(
          child: Column(
            children: [
              _TripHeader(trip: trip),
              const Divider(height: 1),
              Expanded(child: _StudentList(stops: trip.stops)),
              const Divider(height: 1),
              _NavigationControls(trip: trip),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripHeader extends StatelessWidget {
  final DriverTrip trip;
  const _TripHeader({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(responsiveWidth(context, 20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trip ${trip.tripNumber}', style: Theme.of(context).textTheme.titleLarge),
              Text('${trip.departLocal} – ${trip.arriveLocal}'),
            ],
          ),
          Chip(label: Text('${trip.studentCount} students')),
        ],
      ),
    );
  }
}

class _StudentList extends StatelessWidget {
  final List<DriverStop> stops;
  const _StudentList({required this.stops});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripProgressCubit, TripProgressState>(
      builder: (context, progress) {
        return ListView.separated(
          padding: EdgeInsets.all(responsiveWidth(context, 16)),
          itemCount: stops.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final stop = stops[index];
            final isCurrent = !progress.isFinished && progress.currentIndex == index;
            final isDone = index < progress.currentIndex;
            return ListTile(
              key: Key('tripStop_${stop.studentId}'),
              tileColor: isCurrent ? AppColors.primary.withValues(alpha: 0.08) : null,
              leading: CircleAvatar(
                backgroundColor: isDone ? AppColors.success : AppColors.primary,
                child: isDone
                    ? const Icon(Icons.check, color: Colors.white)
                    : Text('${stop.order}', style: const TextStyle(color: Colors.white)),
              ),
              title: Text(stop.displayName),
              subtitle: Text('ETA ${stop.etaLocal}'),
              trailing: isCurrent ? const Icon(Icons.navigation, color: AppColors.primary) : null,
            );
          },
        );
      },
    );
  }
}

class _NavigationControls extends StatelessWidget {
  final DriverTrip trip;
  const _NavigationControls({required this.trip});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripProgressCubit, TripProgressState>(
      builder: (context, progress) {
        return Padding(
          padding: EdgeInsets.all(responsiveWidth(context, 16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(progress.progressLabel, style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: responsiveHeight(context, 12)),
              if (progress.isFinished)
                const Text('Trip finished — all stops handled.', key: Key('tripFinishedText'))
              else
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        key: const Key('navigateButton'),
                        onPressed: () => _openNavigation(context, progress.currentStop!),
                        icon: const Icon(Icons.navigation_outlined),
                        label: const Text('Navigate'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('markDoneButton'),
                        onPressed: () => context.read<TripProgressCubit>().markCurrentDoneAndAdvance(),
                        child: const Text('Picked up / Next'),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: responsiveHeight(context, 12)),
              OutlinedButton.icon(
                key: const Key('viewFullRouteButton'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TripMapPage(trip: trip, activeStop: progress.currentStop),
                  ),
                ),
                icon: const Icon(Icons.map_outlined),
                label: const Text('View full route'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openNavigation(BuildContext context, DriverStop stop) async {
    final location = stop.location;
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location available for this stop yet.')),
      );
      return;
    }

    // Exactly one destination, always — Google Maps' navigation deep link
    // does not reliably support more, and a trip can have far more stops
    // than that.
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${location.lat},${location.lng}'
      '&travelmode=driving',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the maps app.')),
      );
    }
  }
}
