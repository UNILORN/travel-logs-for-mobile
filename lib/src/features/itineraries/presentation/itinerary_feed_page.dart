import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';

class ItineraryFeedPage extends ConsumerWidget {
  const ItineraryFeedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final itineraries = ref.watch(userItinerariesProvider);
    final user = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tripsTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(
        currentTab: MainTab.itineraries,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userItinerariesProvider),
        child: itineraries.when(
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(l10n.noItineraries),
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
                final itinerary = items[index];
                return _ItineraryFeedCard(
                  itinerary: itinerary,
                  canEdit: itinerary.canEdit(user?.uid ?? ''),
                );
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

class _ItineraryFeedCard extends StatelessWidget {
  const _ItineraryFeedCard({required this.itinerary, required this.canEdit});

  final Itinerary itinerary;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final days = itinerary.endDate.difference(itinerary.startDate).inDays + 1;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push('/itineraries/${itinerary.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.route,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itinerary.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${itinerary.destination} / '
                          '${l10n.dateLabel(itinerary.startDate)} - ${l10n.dateLabel(itinerary.endDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    canEdit ? Icons.edit_outlined : Icons.visibility_outlined,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 16 / 10,
              child: CustomPaint(
                painter: _ItineraryRoutePainter(itinerary),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetricChip(
                          icon: Icons.place_outlined,
                          label: itinerary.destination,
                        ),
                        _MetricChip(
                          icon: Icons.calendar_today_outlined,
                          label: days <= 1 ? '1 day' : '$days days',
                        ),
                        _MetricChip(
                          icon: Icons.people_alt_outlined,
                          label: '${itinerary.memberIds.length}',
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
                    Icons.update_outlined,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.dateTimeLabel(itinerary.updatedAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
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

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label});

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

class _ItineraryRoutePainter extends CustomPainter {
  const _ItineraryRoutePainter(this.itinerary);

  final Itinerary itinerary;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE8F3F1);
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

    final seed = itinerary.id.codeUnits.fold<int>(0, (sum, code) => sum + code);
    final route = <Offset>[];
    for (var index = 0; index < 8; index += 1) {
      final t = index / 7;
      final wave = math.sin((t * math.pi * 2.4) + seed);
      final bend = math.cos((t * math.pi * 3.2) + seed / 9);
      route.add(
        Offset(
          24 + t * (size.width - 48),
          size.height * (0.50 + wave * 0.20 + bend * 0.08),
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
        ..color = const Color(0xFF005F73).withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF005F73)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(route.first, 8, Paint()..color = const Color(0xFF00796B));
    canvas.drawCircle(route.last, 8, Paint()..color = const Color(0xFFC2410C));
    canvas.drawCircle(route.first, 4, Paint()..color = Colors.white);
    canvas.drawCircle(route.last, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _ItineraryRoutePainter oldDelegate) {
    return oldDelegate.itinerary != itinerary;
  }
}
