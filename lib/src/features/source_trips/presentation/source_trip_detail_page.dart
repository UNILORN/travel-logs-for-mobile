import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/presentation/itinerary_detail_bottom_navigation.dart';
import '../domain/source_trip_models.dart';
import '../providers.dart';

class SourceTripDetailPage extends ConsumerWidget {
  const SourceTripDetailPage({
    super.key,
    required this.tripId,
    this.currentTab = ItineraryDetailTab.itinerary,
  });

  final String tripId;
  final ItineraryDetailTab currentTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(sourceTripProvider(tripId));
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip not found')),
        body: const Center(
          child: Text('The selected source trip was not found.'),
        ),
      );
    }

    final isNavigateTab = currentTab == ItineraryDetailTab.navigate;

    return Scaffold(
      extendBody: isNavigateTab,
      bottomNavigationBar: ItineraryDetailBottomNavigation(
        itineraryId: trip.id,
        currentTab: currentTab,
        routeBasePath: '/source-trips/${trip.id}',
      ),
      body: isNavigateTab
          ? _NavigateTab(trip: trip)
          : NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 240,
                  leading: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    background: _TripHero(trip: trip),
                  ),
                ),
              ],
              body: switch (currentTab) {
                ItineraryDetailTab.itinerary => _PlanTab(trip: trip),
                ItineraryDetailTab.budget => _BudgetTab(trip: trip),
                ItineraryDetailTab.report => _ReportTab(trip: trip),
                ItineraryDetailTab.navigate => _NavigateTab(trip: trip),
              },
            ),
    );
  }
}

class _TripHero extends StatelessWidget {
  const _TripHero({required this.trip});

  final SourceTrip trip;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          trip.coverImage,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF005F73), Color(0xFFEE9B00)],
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroChip(icon: Icons.place_outlined, label: trip.destination),
              _HeroChip(
                icon: Icons.calendar_today_outlined,
                label: _dateRange(trip),
              ),
              _HeroChip(icon: Icons.flag_outlined, label: trip.status.label),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanTab extends StatelessWidget {
  const _PlanTab({required this.trip});

  final SourceTrip trip;

  @override
  Widget build(BuildContext context) {
    final days = {
      for (var day = 1; day <= trip.dayCount; day++)
        day: trip.spots.where((spot) => spot.day == day).toList(),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _StatsRow(
          stats: [
            _StatData('Days', '${trip.dayCount}'),
            _StatData('Spots', '${trip.spots.length}'),
            _StatData(
              'Distance',
              '${trip.totalDistanceKm.toStringAsFixed(1)} km',
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final entry in days.entries) ...[
          Text(
            'Day ${entry.key}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (entry.value.isEmpty)
            const Card(child: ListTile(title: Text('No spots planned.'))),
          for (final spot in entry.value) _SpotTile(spot: spot),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _NavigateTab extends StatefulWidget {
  const _NavigateTab({required this.trip});

  final SourceTrip trip;

  @override
  State<_NavigateTab> createState() => _NavigateTabState();
}

class _NavigateTabState extends State<_NavigateTab> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final spots = widget.trip.spots;
    final active = spots[_activeIndex];
    final points = spots.map(_sourcePoint).toList();
    final nextSpot = _activeIndex + 1 < spots.length
        ? spots[_activeIndex + 1]
        : null;

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: _sourcePoint(active),
              initialZoom: 14,
              interactionOptions: const InteractionOptions(
                flags:
                    InteractiveFlag.drag |
                    InteractiveFlag.pinchZoom |
                    InteractiveFlag.doubleTapZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'net.unilorn.travellogs',
              ),
              PolylineLayer(
                polylines: [
                  if (points.length > 1)
                    Polyline(
                      points: points,
                      color: Theme.of(context).colorScheme.primary,
                      strokeWidth: 5,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (var index = 0; index < spots.length; index += 1)
                    Marker(
                      point: _sourcePoint(spots[index]),
                      width: 132,
                      height: 64,
                      alignment: Alignment.topCenter,
                      child: _SourceMapPin(
                        index: index + 1,
                        label: spots[index].name,
                        selected: index == _activeIndex,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: MediaQuery.paddingOf(context).top + 12,
          child: _SourceNavigationHud(
            active: active,
            nextSpot: nextSpot,
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/itineraries');
              }
            },
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 96,
          child: _SourceNavigationDetail(
            active: active,
            activeIndex: _activeIndex,
            spotCount: spots.length,
            onPrevious: _activeIndex == 0
                ? null
                : () => setState(() => _activeIndex -= 1),
            onNext: _activeIndex == spots.length - 1
                ? null
                : () => setState(() => _activeIndex += 1),
            onChanged: (value) => setState(() => _activeIndex = value.round()),
          ),
        ),
      ],
    );
  }
}

class _SourceNavigationHud extends StatelessWidget {
  const _SourceNavigationHud({
    required this.active,
    required this.nextSpot,
    required this.onBack,
  });

  final SourceSpot active;
  final SourceSpot? nextSpot;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.94),
          shape: const CircleBorder(),
          elevation: 8,
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SourceHudCard(
            label: '\u73fe\u5728\u6642\u523b',
            title: _time(now),
            subtitle: _date(now),
            icon: Icons.schedule,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SourceHudCard(
                label: '\u6b21\u306eSpot',
                title: nextSpot?.name ?? '\u6700\u7d42\u30b9\u30dd\u30c3\u30c8',
                subtitle: nextSpot == null
                    ? '--:--'
                    : 'Day ${nextSpot!.day} ${nextSpot!.time}-${nextSpot!.endTime}',
                icon: Icons.flag_outlined,
              ),
              const SizedBox(height: 8),
              _SourceHudCard(
                label: '\u30a8\u30ea\u30a2',
                title: active.name,
                subtitle: '${active.time}-${active.endTime}',
                icon: Icons.place,
                dense: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceHudCard extends StatelessWidget {
  const _SourceHudCard({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.dense = false,
  });

  final String label;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: dense ? 9 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: dense ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style:
                  (dense
                          ? theme.textTheme.titleSmall
                          : theme.textTheme.titleMedium)
                      ?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceNavigationDetail extends StatelessWidget {
  const _SourceNavigationDetail({
    required this.active,
    required this.activeIndex,
    required this.spotCount,
    required this.onPrevious,
    required this.onNext,
    required this.onChanged,
  });

  final SourceSpot active;
  final int activeIndex;
  final int spotCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Slider(
                    value: activeIndex.toDouble(),
                    min: 0,
                    max: (spotCount - 1).toDouble(),
                    divisions: spotCount - 1,
                    label: active.name,
                    onChanged: onChanged,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Text(
              'Day ${active.day}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              active.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              '${active.time}-${active.endTime}  ${active.transport.label}  '
              '${active.distanceKm.toStringAsFixed(1)} km',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              active.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceMapPin extends StatelessWidget {
  const _SourceMapPin({
    required this.index,
    required this.label,
    required this.selected,
  });

  final int index;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : const Color(0xFF6B7280);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.white,
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Icon(Icons.arrow_drop_down, color: color, size: 26),
      ],
    );
  }
}

class _BudgetTab extends StatelessWidget {
  const _BudgetTab({required this.trip});

  final SourceTrip trip;

  @override
  Widget build(BuildContext context) {
    final progress = trip.budget == 0 ? 0.0 : trip.totalSpent / trip.budget;
    final grouped = <SourceExpenseCategory, int>{};
    for (final expense in trip.expenses) {
      grouped.update(
        expense.category,
        (value) => value + expense.total,
        ifAbsent: () => expense.total,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Budget usage',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: progress.clamp(0, 1)),
                const SizedBox(height: 12),
                Text(
                  '${_yen(trip.totalSpent)} spent / ${_yen(trip.budget)} budget',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  trip.remainingBudget >= 0
                      ? '${_yen(trip.remainingBudget)} remaining'
                      : '${_yen(trip.remainingBudget.abs())} over budget',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in grouped.entries)
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(_categoryIcon(entry.key))),
              title: Text(entry.key.label),
              trailing: Text(_yen(entry.value)),
            ),
          ),
        const SizedBox(height: 12),
        Text('Expense detail', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final expense in trip.expenses)
          Card(
            child: ListTile(
              title: Text(expense.name),
              subtitle: Text(expense.category.label),
              trailing: Text(_yen(expense.total)),
            ),
          ),
      ],
    );
  }
}

class _ReportTab extends ConsumerWidget {
  const _ReportTab({required this.trip});

  final SourceTrip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byDay = <int, double>{};
    final byTransport = <SourceTransportType, double>{};
    for (final spot in trip.spots) {
      byDay.update(
        spot.day,
        (value) => value + spot.distanceKm,
        ifAbsent: () => spot.distanceKm,
      );
      byTransport.update(
        spot.transport,
        (value) => value + spot.distanceKm,
        ifAbsent: () => spot.distanceKm,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _StatsRow(
          stats: [
            _StatData('Total', '${trip.totalDistanceKm.toStringAsFixed(1)} km'),
            _StatData('Spent', _yen(trip.totalSpent)),
            _StatData(
              'Per day',
              _yen((trip.totalSpent / trip.dayCount).round()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Daily distance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final entry in byDay.entries)
          _MetricBar(
            label: 'Day ${entry.key}',
            valueLabel: '${entry.value.toStringAsFixed(1)} km',
            value: entry.value,
            max: byDay.values.reduce(
              (left, right) => left > right ? left : right,
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Transport breakdown',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final entry in byTransport.entries)
          _MetricBar(
            label: entry.key.label,
            valueLabel: '${entry.value.toStringAsFixed(1)} km',
            value: entry.value,
            max: byTransport.values.reduce(
              (left, right) => left > right ? left : right,
            ),
          ),
        const SizedBox(height: 16),
        if (trip.status != SourceTripStatus.archived)
          FilledButton.icon(
            onPressed: () {
              ref
                  .read(sourceTripControllerProvider.notifier)
                  .archiveTrip(trip.id);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Trip archived.')));
            },
            icon: const Icon(Icons.archive_outlined),
            label: const Text('Archive trip'),
          ),
      ],
    );
  }
}

class _SpotTile extends StatelessWidget {
  const _SpotTile({required this.spot});

  final SourceSpot spot;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(spot.image),
          onBackgroundImageError: (_, _) {},
          child: const Icon(Icons.place_outlined),
        ),
        title: Text(spot.name),
        subtitle: Text(
          '${spot.time}-${spot.endTime}  ${spot.transport.label}\n${spot.notes}',
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<_StatData> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final stat in stats)
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stat.label,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stat.value,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatData {
  const _StatData(this.label, this.value);

  final String label;
  final String value;
}

class _MetricBar extends StatelessWidget {
  const _MetricBar({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.max,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : value / max;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(valueLabel),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: ratio.clamp(0, 1)),
        ],
      ),
    );
  }
}

IconData _categoryIcon(SourceExpenseCategory category) {
  switch (category) {
    case SourceExpenseCategory.transport:
      return Icons.train_outlined;
    case SourceExpenseCategory.accommodation:
      return Icons.hotel_outlined;
    case SourceExpenseCategory.activity:
      return Icons.local_activity_outlined;
    case SourceExpenseCategory.food:
      return Icons.restaurant_outlined;
    case SourceExpenseCategory.other:
      return Icons.more_horiz;
  }
}

String _dateRange(SourceTrip trip) =>
    '${_date(trip.startDate)} - ${_date(trip.endDate)}';

String _date(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}.$month.$day';
}

String _time(DateTime value) {
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}:'
      '${value.second.toString().padLeft(2, '0')}';
}

LatLng _sourcePoint(SourceSpot spot) {
  return LatLng(spot.latitude, spot.longitude);
}

String _yen(num value) => 'JPY ${value.toStringAsFixed(0)}';
