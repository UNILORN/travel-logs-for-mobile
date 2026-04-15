import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/app_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../itineraries/domain/itinerary_models.dart';
import '../../itineraries/providers.dart';
import '../../tracking/domain/tracking_models.dart';
import '../../tracking/tracking_session_controller.dart';

class NavigationPage extends ConsumerStatefulWidget {
  const NavigationPage({super.key});

  @override
  ConsumerState<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends ConsumerState<NavigationPage> {
  String? _selectedItineraryId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itinerariesAsync = ref.watch(userItinerariesProvider);
    final trackingState = ref.watch(trackingSessionControllerProvider);

    ref.listen<TrackingSessionState>(trackingSessionControllerProvider, (previous, next) {
      final recordId = next.savedRecordId;
      if (recordId != null && recordId != previous?.savedRecordId && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.trackingSessionSaved)));
        ref.read(trackingSessionControllerProvider.notifier).clearSavedRecord();
        context.push('/bookshelf/$recordId');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navigateTitle),
        actions: [
          IconButton(
            onPressed: () => context.push('/ai/plan'),
            icon: const Icon(Icons.auto_awesome),
            tooltip: l10n.aiPlanner,
          ),
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AppTab.navigate,
      ),
      body: itinerariesAsync.when(
        data: (itineraries) {
          final selected = _resolveSelectedItinerary(itineraries);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.todayNavigation,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selected?.id,
                        items: itineraries
                            .map(
                              (itinerary) => DropdownMenuItem(
                                value: itinerary.id,
                                child: Text(itinerary.title),
                              ),
                            )
                            .toList(),
                        onChanged: itineraries.isEmpty
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedItineraryId = value;
                                });
                              },
                        decoration: InputDecoration(
                          labelText: l10n.activeItineraryLabel,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (selected == null)
                        Text(l10n.selectItineraryHint)
                      else ...[
                        _TodayPlanSummary(itinerary: selected),
                        const SizedBox(height: 16),
                        _TrackingControlCard(
                          itinerary: selected,
                          isBusy: trackingState.status == TrackingStatus.saving,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _TrackingStatusCard(state: trackingState),
            ],
          );
        },
        error: (error, stackTrace) =>
            Center(child: Text(l10n.userFacingError(error))),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Itinerary? _resolveSelectedItinerary(List<Itinerary> itineraries) {
    if (itineraries.isEmpty) {
      return null;
    }
    final selectedId = _selectedItineraryId;
    if (selectedId == null) {
      return itineraries.first;
    }
    return itineraries.where((item) => item.id == selectedId).toList().firstOrNull ??
        itineraries.first;
  }
}

class _TodayPlanSummary extends ConsumerWidget {
  const _TodayPlanSummary({required this.itinerary});

  final Itinerary itinerary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detailAsync = ref.watch(itineraryDetailProvider(itinerary.id));

    return detailAsync.when(
      data: (detail) {
        final today = detail?.days.where((day) => _isSameDate(day.date, DateTime.now())).toList();
        final todayDay = today == null || today.isEmpty ? null : today.first;
        final nextActivity = todayDay?.activities.firstOrNull;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              itinerary.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(itinerary.destination),
            const SizedBox(height: 12),
            if (todayDay == null)
              Text(l10n.noTodayPlan)
            else ...[
              Text(l10n.daySummary(todayDay.dayNumber, todayDay.summary)),
              if (nextActivity != null) ...[
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.place)),
                  title: Text(nextActivity.title),
                  subtitle: Text(
                    '${nextActivity.locationName}\n${nextActivity.notes}',
                  ),
                  isThreeLine: nextActivity.notes.isNotEmpty,
                ),
              ],
            ],
          ],
        );
      },
      error: (error, stackTrace) => Text(l10n.userFacingError(error)),
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LinearProgressIndicator(),
      ),
    );
  }

  bool _isSameDate(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

class _TrackingControlCard extends ConsumerWidget {
  const _TrackingControlCard({
    required this.itinerary,
    required this.isBusy,
  });

  final Itinerary itinerary;
  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(trackingSessionControllerProvider);
    final controller = ref.read(trackingSessionControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.actionLogSession,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: state.isRunning || isBusy ? null : () => controller.start(itinerary),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.start),
            ),
            FilledButton.tonalIcon(
              onPressed: state.isRunning && !isBusy ? controller.stop : null,
              icon: const Icon(Icons.stop),
              label: Text(l10n.stop),
            ),
            OutlinedButton.icon(
              onPressed: state.isStopped && !isBusy ? () => controller.save(itinerary) : null,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(l10n.saveToCloud),
            ),
            OutlinedButton(
              onPressed: state.isStopped && !isBusy ? controller.discard : null,
              child: Text(l10n.discard),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrackingStatusCard extends StatelessWidget {
  const _TrackingStatusCard({required this.state});

  final TrackingSessionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trackingStatus, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l10n.statusValue(l10n.statusLabel(state.status.name))),
            if (state.itineraryTitle != null) Text(l10n.tripValue(state.itineraryTitle!)),
            if (state.startedAt != null) Text(l10n.startedValue(l10n.dateTimeLabel(state.startedAt!))),
            if (state.endedAt != null) Text(l10n.endedValue(l10n.dateTimeLabel(state.endedAt!))),
            Text(l10n.pointsValue(state.points.length)),
            Text(l10n.distanceValue(state.distanceMeters)),
            Text(l10n.transportValue(l10n.transportLabel(state.transportLabel))),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.userFacingError(state.errorMessage!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
