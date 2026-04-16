import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/source_trip_models.dart';
import '../providers.dart';

class SourceTripDetailPage extends ConsumerWidget {
  const SourceTripDetailPage({super.key, required this.tripId});

  final String tripId;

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

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: 260,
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
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(42),
                child: Material(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.94),
                  child: const TabBar(
                    labelPadding: EdgeInsets.zero,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: [
                      SizedBox(
                        height: 42,
                        child: Tab(icon: Icon(Icons.route_outlined)),
                      ),
                      SizedBox(
                        height: 42,
                        child: Tab(icon: Icon(Icons.navigation_outlined)),
                      ),
                      SizedBox(
                        height: 42,
                        child: Tab(icon: Icon(Icons.payments_outlined)),
                      ),
                      SizedBox(
                        height: 42,
                        child: Tab(icon: Icon(Icons.insights_outlined)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _PlanTab(trip: trip),
              _NavigateTab(trip: trip),
              _BudgetTab(trip: trip),
              _ReportTab(trip: trip),
            ],
          ),
        ),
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
          bottom: 58,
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CustomPaint(
                  painter: _RoutePreviewPainter(spots),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Chip(
                        avatar: const Icon(Icons.map_outlined, size: 16),
                        label: Text('${spots.length} route points'),
                      ),
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: CircleAvatar(child: Text('${_activeIndex + 1}')),
                title: Text(active.name),
                subtitle: Text(
                  'Day ${active.day}  ${active.time}-${active.endTime}\n'
                  '${active.transport.label}  ${active.distanceKm.toStringAsFixed(1)} km',
                ),
                isThreeLine: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: _activeIndex == 0
                          ? null
                          : () => setState(() => _activeIndex -= 1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Slider(
                        value: _activeIndex.toDouble(),
                        min: 0,
                        max: (spots.length - 1).toDouble(),
                        divisions: spots.length - 1,
                        label: active.name,
                        onChanged: (value) =>
                            setState(() => _activeIndex = value.round()),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: _activeIndex == spots.length - 1
                          ? null
                          : () => setState(() => _activeIndex += 1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SpotTile(spot: active),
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Trip archived in the source bookshelf.'),
                ),
              );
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

class _RoutePreviewPainter extends CustomPainter {
  const _RoutePreviewPainter(this.spots);

  final List<SourceSpot> spots;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE8F3F1);
    canvas.drawRect(Offset.zero & size, background);

    if (spots.isEmpty) {
      return;
    }

    final minLat = spots
        .map((spot) => spot.latitude)
        .reduce((a, b) => a < b ? a : b);
    final maxLat = spots
        .map((spot) => spot.latitude)
        .reduce((a, b) => a > b ? a : b);
    final minLng = spots
        .map((spot) => spot.longitude)
        .reduce((a, b) => a < b ? a : b);
    final maxLng = spots
        .map((spot) => spot.longitude)
        .reduce((a, b) => a > b ? a : b);
    final latRange = (maxLat - minLat).abs() < 0.001 ? 0.001 : maxLat - minLat;
    final lngRange = (maxLng - minLng).abs() < 0.001 ? 0.001 : maxLng - minLng;

    Offset project(SourceSpot spot) {
      final x = 24 + ((spot.longitude - minLng) / lngRange) * (size.width - 48);
      final y =
          24 + (1 - ((spot.latitude - minLat) / latRange)) * (size.height - 48);
      return Offset(x, y);
    }

    final path = Path()
      ..moveTo(project(spots.first).dx, project(spots.first).dy);
    for (final spot in spots.skip(1)) {
      final offset = project(spot);
      path.lineTo(offset.dx, offset.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF005F73)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var index = 0; index < spots.length; index += 1) {
      final offset = project(spots[index]);
      canvas.drawCircle(offset, 8, Paint()..color = const Color(0xFFEE9B00));
      canvas.drawCircle(offset, 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePreviewPainter oldDelegate) =>
      oldDelegate.spots != spots;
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

String _yen(num value) => 'JPY ${value.toStringAsFixed(0)}';
