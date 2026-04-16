import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../domain/trip_record_models.dart';
import '../providers.dart';

class TripRecordListPage extends ConsumerWidget {
  const TripRecordListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ref.watch(userTripRecordsProvider);
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';

    return Scaffold(
      appBar: AppBar(
        title: Text(isJapanese ? '記録一覧' : 'Records'),
        actions: [
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(
        currentTab: MainTab.records,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userTripRecordsProvider),
        child: records.when(
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(l10n.noSavedRecords),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                return _RecordFeedCard(record: items[index]);
              },
            );
          },
          error: (error, stackTrace) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.userFacingError(error)),
                ),
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _RecordFeedCard extends StatelessWidget {
  const _RecordFeedCard({required this.record});

  final TripRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push('/bookshelf/${record.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colorScheme.secondaryContainer,
                    child: Icon(
                      Icons.location_pin,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${record.destination} / ${l10n.dateTimeLabel(record.startedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CustomPaint(
                painter: _RecordRoutePainter(record),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _RecordMetricChip(
                          icon: Icons.timeline,
                          label:
                              '${record.distanceMeters.toStringAsFixed(0)} m',
                        ),
                        _RecordMetricChip(
                          icon: Icons.timer_outlined,
                          label: l10n.durationLabel(record.durationSeconds),
                        ),
                        _RecordMetricChip(
                          icon: Icons.route_outlined,
                          label: '${record.sessionCount} sessions',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    record.status,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    l10n.dateTimeLabel(record.endedAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordMetricChip extends StatelessWidget {
  const _RecordMetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.56),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 5),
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

class _RecordRoutePainter extends CustomPainter {
  const _RecordRoutePainter(this.record);

  final TripRecord record;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE8F1EC);
    canvas.drawRect(Offset.zero & size, background);

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += size.width / 5) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += size.height / 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final seed = record.id.codeUnits.fold<int>(0, (sum, code) => sum + code);
    final route = <Offset>[];
    for (var index = 0; index < 9; index += 1) {
      final t = index / 8;
      final wave = math.sin((t * math.pi * 2.2) + seed);
      final bend = math.cos((t * math.pi * 3.1) + seed / 7);
      route.add(
        Offset(
          24 + t * (size.width - 48),
          size.height * (0.52 + wave * 0.22 + bend * 0.08),
        ),
      );
    }

    final path = Path()..moveTo(route.first.dx, route.first.dy);
    for (var index = 1; index < route.length; index += 1) {
      final previous = route[index - 1];
      final point = route[index];
      final control = Offset((previous.dx + point.dx) / 2, previous.dy);
      path.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFEF6C00).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFEF6C00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(route.first, 8, Paint()..color = const Color(0xFF005F73));
    canvas.drawCircle(route.last, 8, Paint()..color = const Color(0xFFEE9B00));
    canvas.drawCircle(route.first, 4, Paint()..color = Colors.white);
    canvas.drawCircle(route.last, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RecordRoutePainter oldDelegate) =>
      oldDelegate.record != record;
}
