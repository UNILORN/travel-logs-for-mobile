import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/presentation/itinerary_detail_bottom_navigation.dart';
import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../itineraries/domain/itinerary_models.dart';
import '../../itineraries/providers.dart';
import '../../tracking/domain/tracking_models.dart';
import '../../tracking/tracking_session_controller.dart';

class NavigationPage extends ConsumerStatefulWidget {
  const NavigationPage({super.key, this.itineraryId});

  final String? itineraryId;

  @override
  ConsumerState<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends ConsumerState<NavigationPage> {
  String? _selectedItineraryId;
  int? _selectedNodeIndex;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itinerariesAsync = ref.watch(userItinerariesProvider);
    final trackingState = ref.watch(trackingSessionControllerProvider);

    ref.listen<TrackingSessionState>(trackingSessionControllerProvider, (
      previous,
      next,
    ) {
      final recordId = next.savedRecordId;
      if (recordId != null && recordId != previous?.savedRecordId && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.trackingSessionSaved)));
        ref.read(trackingSessionControllerProvider.notifier).clearSavedRecord();
        context.push('/records/$recordId');
      }
    });

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: widget.itineraryId == null
          ? const MainBottomNavigation(currentTab: MainTab.create)
          : ItineraryDetailBottomNavigation(
              itineraryId: widget.itineraryId!,
              currentTab: ItineraryDetailTab.navigate,
            ),
      body: widget.itineraryId == null
          ? itinerariesAsync.when(
              data: (itineraries) {
                final selected = _resolveSelectedItinerary(itineraries);
                if (selected == null) {
                  return _EmptyNavigationState(
                    message: l10n.selectItineraryHint,
                  );
                }
                return ref
                    .watch(itineraryDetailProvider(selected.id))
                    .when(
                      data: (detail) {
                        if (detail == null) {
                          return _EmptyNavigationState(
                            message: l10n.userFacingError(
                              'Itinerary not found.',
                            ),
                          );
                        }
                        final nodes = _TravelNode.fromDetail(detail);
                        final snapshot = _NavigationSnapshot.fromNodes(
                          nodes: nodes,
                          now: _now,
                          selectedIndex: _selectedNodeIndex,
                          destination: selected.destination,
                        );
                        return _MapNavigationView(
                          itineraries: itineraries,
                          selectedItinerary: selected,
                          detail: detail,
                          nodes: nodes,
                          snapshot: snapshot,
                          now: _now,
                          trackingState: trackingState,
                          topInset: MediaQuery.paddingOf(context).top + 12,
                          bottomInset: 86,
                          onBack: () => _goBack(context),
                          canSelectItinerary: true,
                          onSelectItinerary: (value) {
                            setState(() {
                              _selectedItineraryId = value;
                              _selectedNodeIndex = null;
                            });
                          },
                          onSelectNode: (index) {
                            setState(() => _selectedNodeIndex = index);
                          },
                        );
                      },
                      error: (error, stackTrace) =>
                          Center(child: Text(l10n.userFacingError(error))),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                    );
              },
              error: (error, stackTrace) =>
                  Center(child: Text(l10n.userFacingError(error))),
              loading: () => const Center(child: CircularProgressIndicator()),
            )
          : ref
                .watch(itineraryDetailProvider(widget.itineraryId!))
                .when(
                  data: (detail) {
                    if (detail == null) {
                      return _EmptyNavigationState(
                        message: l10n.userFacingError('Itinerary not found.'),
                      );
                    }
                    final nodes = _TravelNode.fromDetail(detail);
                    final snapshot = _NavigationSnapshot.fromNodes(
                      nodes: nodes,
                      now: _now,
                      selectedIndex: _selectedNodeIndex,
                      destination: detail.itinerary.destination,
                    );
                    return _MapNavigationView(
                      itineraries: [detail.itinerary],
                      selectedItinerary: detail.itinerary,
                      detail: detail,
                      nodes: nodes,
                      snapshot: snapshot,
                      now: _now,
                      trackingState: trackingState,
                      topInset: MediaQuery.paddingOf(context).top + 12,
                      bottomInset: 86,
                      onBack: () => _goBack(context),
                      canSelectItinerary: false,
                      onSelectItinerary: (_) {},
                      onSelectNode: (index) {
                        setState(() => _selectedNodeIndex = index);
                      },
                    );
                  },
                  error: (error, stackTrace) =>
                      Center(child: Text(l10n.userFacingError(error))),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                ),
    );
  }

  Itinerary? _resolveSelectedItinerary(List<Itinerary> itineraries) {
    if (itineraries.isEmpty) return null;
    final selectedId = _selectedItineraryId;
    if (selectedId == null) return itineraries.first;
    return itineraries.where((item) => item.id == selectedId).firstOrNull ??
        itineraries.first;
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/itineraries');
  }
}

class ItineraryNavigationTab extends ConsumerStatefulWidget {
  const ItineraryNavigationTab({super.key, required this.itineraryId});

  final String itineraryId;

  @override
  ConsumerState<ItineraryNavigationTab> createState() =>
      _ItineraryNavigationTabState();
}

class _ItineraryNavigationTabState
    extends ConsumerState<ItineraryNavigationTab> {
  int? _selectedNodeIndex;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trackingState = ref.watch(trackingSessionControllerProvider);

    ref.listen<TrackingSessionState>(trackingSessionControllerProvider, (
      previous,
      next,
    ) {
      final recordId = next.savedRecordId;
      if (recordId != null && recordId != previous?.savedRecordId && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.trackingSessionSaved)));
        ref.read(trackingSessionControllerProvider.notifier).clearSavedRecord();
        context.push('/records/$recordId');
      }
    });

    return ref
        .watch(itineraryDetailProvider(widget.itineraryId))
        .when(
          data: (detail) {
            if (detail == null) {
              return _EmptyNavigationState(
                message: l10n.userFacingError('Itinerary not found.'),
              );
            }
            final nodes = _TravelNode.fromDetail(detail);
            final snapshot = _NavigationSnapshot.fromNodes(
              nodes: nodes,
              now: _now,
              selectedIndex: _selectedNodeIndex,
              destination: detail.itinerary.destination,
            );
            return _MapNavigationView(
              itineraries: [detail.itinerary],
              selectedItinerary: detail.itinerary,
              detail: detail,
              nodes: nodes,
              snapshot: snapshot,
              now: _now,
              trackingState: trackingState,
              topInset: 12,
              bottomInset: 96,
              onBack: () => _goBack(context),
              canSelectItinerary: false,
              onSelectItinerary: (_) {},
              onSelectNode: (index) {
                setState(() => _selectedNodeIndex = index);
              },
            );
          },
          error: (error, stackTrace) =>
              Center(child: Text(l10n.userFacingError(error))),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/itineraries');
  }
}

class _MapNavigationView extends ConsumerWidget {
  const _MapNavigationView({
    required this.itineraries,
    required this.selectedItinerary,
    required this.detail,
    required this.nodes,
    required this.snapshot,
    required this.now,
    required this.trackingState,
    required this.topInset,
    required this.bottomInset,
    required this.onBack,
    required this.canSelectItinerary,
    required this.onSelectItinerary,
    required this.onSelectNode,
  });

  final List<Itinerary> itineraries;
  final Itinerary selectedItinerary;
  final ItineraryDetail detail;
  final List<_TravelNode> nodes;
  final _NavigationSnapshot snapshot;
  final DateTime now;
  final TrackingSessionState trackingState;
  final double topInset;
  final double bottomInset;
  final VoidCallback onBack;
  final bool canSelectItinerary;
  final ValueChanged<String?> onSelectItinerary;
  final ValueChanged<int> onSelectNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: snapshot.mapCenter,
              initialZoom: 14.2,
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
                  if (snapshot.routePoints.length > 1)
                    Polyline(
                      points: snapshot.routePoints,
                      color: colors.primary.withValues(alpha: 0.72),
                      strokeWidth: 5,
                    ),
                ],
              ),
              MarkerLayer(markers: snapshot.markers.map(_marker).toList()),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: topInset,
          child: _TopHud(
            itineraries: itineraries,
            selectedItinerary: selectedItinerary,
            snapshot: snapshot,
            now: now,
            onBack: onBack,
            canSelectItinerary: canSelectItinerary,
            onSelectItinerary: onSelectItinerary,
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: bottomInset,
          child: _BottomPanel(
            itinerary: selectedItinerary,
            detail: detail,
            nodes: nodes,
            snapshot: snapshot,
            trackingState: trackingState,
            onSelectNode: onSelectNode,
          ),
        ),
        Positioned(right: 18, bottom: 330, child: _MapAttributionBadge()),
      ],
    );
  }

  Marker _marker(_MapMarkerData data) {
    return Marker(
      point: data.point,
      width: 148,
      height: 72,
      alignment: Alignment.topCenter,
      child: _MapPin(data: data),
    );
  }
}

class _TopHud extends StatelessWidget {
  const _TopHud({
    required this.itineraries,
    required this.selectedItinerary,
    required this.snapshot,
    required this.now,
    required this.onBack,
    required this.canSelectItinerary,
    required this.onSelectItinerary,
  });

  final List<Itinerary> itineraries;
  final Itinerary selectedItinerary;
  final _NavigationSnapshot snapshot;
  final DateTime now;
  final VoidCallback onBack;
  final bool canSelectItinerary;
  final ValueChanged<String?> onSelectItinerary;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MapBackButton(onPressed: onBack),
        const SizedBox(width: 10),
        Expanded(
          child: _MapHudCard(
            label: '\u73fe\u5728\u6642\u523b',
            title: _formatTime(now),
            subtitle: _formatDate(now),
            icon: Icons.schedule,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapHudCard(
                label: '\u6b21\u306eSpot',
                title: snapshot.nextTitle,
                subtitle: snapshot.nextTimeLabel,
                icon: Icons.flag_outlined,
              ),
              const SizedBox(height: 8),
              _MapHudCard(
                label: snapshot.isMoving
                    ? '\u79fb\u52d5'
                    : '\u30a8\u30ea\u30a2',
                title: snapshot.currentTitle,
                subtitle: snapshot.currentTimeLabel,
                icon: snapshot.isMoving ? Icons.directions : Icons.place,
                dense: true,
              ),
              if (canSelectItinerary) ...[
                const SizedBox(height: 8),
                _ItinerarySelector(
                  itineraries: itineraries,
                  selectedItinerary: selectedItinerary,
                  onSelectItinerary: onSelectItinerary,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MapBackButton extends StatelessWidget {
  const _MapBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}

class _MapHudCard extends StatelessWidget {
  const _MapHudCard({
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
      decoration: _panelDecoration(colors),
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
            SizedBox(height: dense ? 4 : 6),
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
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: dense ? FontWeight.w600 : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItinerarySelector extends StatelessWidget {
  const _ItinerarySelector({
    required this.itineraries,
    required this.selectedItinerary,
    required this.onSelectItinerary,
  });

  final List<Itinerary> itineraries;
  final Itinerary selectedItinerary;
  final ValueChanged<String?> onSelectItinerary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _panelDecoration(Theme.of(context).colorScheme),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedItinerary.id,
            isDense: true,
            icon: const Icon(Icons.expand_more),
            isExpanded: true,
            items: itineraries
                .map(
                  (itinerary) => DropdownMenuItem(
                    value: itinerary.id,
                    child: Text(
                      itinerary.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: onSelectItinerary,
          ),
        ),
      ),
    );
  }
}

class _BottomPanel extends ConsumerWidget {
  const _BottomPanel({
    required this.itinerary,
    required this.detail,
    required this.nodes,
    required this.snapshot,
    required this.trackingState,
    required this.onSelectNode,
  });

  final Itinerary itinerary;
  final ItineraryDetail detail;
  final List<_TravelNode> nodes;
  final _NavigationSnapshot snapshot;
  final TrackingSessionState trackingState;
  final ValueChanged<int> onSelectNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = ref.read(trackingSessionControllerProvider.notifier);
    final isBusy = trackingState.status == TrackingStatus.saving;
    return DecoratedBox(
      decoration: _panelDecoration(colors),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TimelineDots(
              nodes: nodes,
              selectedIndex: snapshot.selectedIndex,
              onSelectNode: onSelectNode,
            ),
            const SizedBox(height: 12),
            Text(
              'Day ${snapshot.selectedNode?.day.dayNumber ?? 1}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              snapshot.detailTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              snapshot.detailDescription,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.location_on_outlined,
                  label:
                      snapshot.selectedNode?.activity.locationName ??
                      itinerary.destination,
                ),
                const SizedBox(width: 8),
                _InfoChip(
                  icon: Icons.calendar_today_outlined,
                  label: _formatShortDate(
                    snapshot.selectedNode?.day.date ??
                        detail.itinerary.startDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: trackingState.isRunning || isBusy
                        ? null
                        : () => controller.start(itinerary),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('\u958b\u59cb'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: trackingState.isRunning && !isBusy
                        ? controller.stop
                        : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('\u505c\u6b62'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: '\u4fdd\u5b58',
                  onPressed: trackingState.isStopped && !isBusy
                      ? () => controller.save(itinerary)
                      : null,
                  icon: const Icon(Icons.cloud_upload_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineDots extends StatelessWidget {
  const _TimelineDots({
    required this.nodes,
    required this.selectedIndex,
    required this.onSelectNode,
  });

  final List<_TravelNode> nodes;
  final int selectedIndex;
  final ValueChanged<int> onSelectNode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (nodes.isEmpty) {
      return Container(
        height: 4,
        decoration: BoxDecoration(
          color: colors.outlineVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }
    return SizedBox(
      height: 22,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: nodes.length,
        separatorBuilder: (context, index) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          return Tooltip(
            message: nodes[index].activity.title,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onSelectNode(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 22 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: selected ? colors.primary : const Color(0xFF7BC5B8),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.data});

  final _MapMarkerData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: data.color,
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
                Icon(data.icon, color: Colors.white, size: 17),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    data.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ClipPath(
          clipper: _PinTailClipper(),
          child: Container(width: 18, height: 10, color: data.color),
        ),
      ],
    );
  }
}

class _PinTailClipper extends CustomClipper<ui.Path> {
  @override
  ui.Path getClip(Size size) {
    return ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<ui.Path> oldClipper) => false;
}

class _MapAttributionBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Text(
          'Leaflet | OpenStreetMap',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _EmptyNavigationState extends StatelessWidget {
  const _EmptyNavigationState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

class _NavigationSnapshot {
  const _NavigationSnapshot({
    required this.selectedIndex,
    required this.selectedNode,
    required this.isMoving,
    required this.currentTitle,
    required this.currentTimeLabel,
    required this.nextTitle,
    required this.nextTimeLabel,
    required this.detailTitle,
    required this.detailDescription,
    required this.mapCenter,
    required this.routePoints,
    required this.markers,
  });

  final int selectedIndex;
  final _TravelNode? selectedNode;
  final bool isMoving;
  final String currentTitle;
  final String currentTimeLabel;
  final String nextTitle;
  final String nextTimeLabel;
  final String detailTitle;
  final String detailDescription;
  final LatLng mapCenter;
  final List<LatLng> routePoints;
  final List<_MapMarkerData> markers;

  static _NavigationSnapshot fromNodes({
    required List<_TravelNode> nodes,
    required DateTime now,
    required int? selectedIndex,
    required String destination,
  }) {
    if (nodes.isEmpty) {
      final fallback = _basePointForDestination(destination);
      return _NavigationSnapshot(
        selectedIndex: 0,
        selectedNode: null,
        isMoving: false,
        currentTitle: '\u4e88\u5b9a\u306a\u3057',
        currentTimeLabel: '--:--',
        nextTitle: '\u4e88\u5b9a\u306a\u3057',
        nextTimeLabel: '--:--',
        detailTitle: destination,
        detailDescription:
            '\u8868\u793a\u3067\u304d\u308b\u30b9\u30dd\u30c3\u30c8\u3001\u79fb\u52d5\u3001\u30a8\u30ea\u30a2\u304c\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002',
        mapCenter: fallback,
        routePoints: const [],
        markers: [
          _MapMarkerData(
            point: fallback,
            label: destination,
            color: const Color(0xFF005F73),
            icon: Icons.place,
          ),
        ],
      );
    }

    final active = _resolveActiveIndex(nodes, now);
    final displayIndex = (selectedIndex ?? active.displayIndex).clamp(
      0,
      nodes.length - 1,
    );
    final selectedNode = nodes[displayIndex];
    final previousNode = active.previousIndex == null
        ? null
        : nodes[active.previousIndex!];
    final currentNode = active.currentIndex == null
        ? null
        : nodes[active.currentIndex!];
    final nextNode = active.nextIndex == null ? null : nodes[active.nextIndex!];
    final routePoints = List<LatLng>.generate(
      nodes.length,
      (index) => _pointForNode(nodes[index], index, nodes.length, destination),
    );
    final currentPoint = active.isMoving
        ? _midpoint(
            previousNode == null
                ? routePoints.first
                : routePoints[active.previousIndex!],
            nextNode == null
                ? routePoints.last
                : routePoints[active.nextIndex!],
          )
        : routePoints[active.currentIndex ?? active.displayIndex];
    final markers = <_MapMarkerData>[
      if (previousNode != null)
        _MapMarkerData(
          point: routePoints[active.previousIndex!],
          label: previousNode.activity.title,
          color: const Color(0xFF6B7280),
          icon: Icons.history,
        ),
      _MapMarkerData(
        point: currentPoint,
        label: active.isMoving
            ? '\u79fb\u52d5\u4e2d'
            : currentNode?.activity.title ?? selectedNode.activity.title,
        color: active.isMoving
            ? const Color(0xFF111827)
            : const Color(0xFF00796B),
        icon: active.isMoving ? Icons.directions : Icons.place,
      ),
      if (nextNode != null)
        _MapMarkerData(
          point: routePoints[active.nextIndex!],
          label: nextNode.activity.title,
          color: const Color(0xFFC2410C),
          icon: Icons.flag,
        ),
    ];

    return _NavigationSnapshot(
      selectedIndex: displayIndex,
      selectedNode: selectedNode,
      isMoving: active.isMoving,
      currentTitle: active.isMoving
          ? '\u79fb\u52d5\u4e2d'
          : currentNode?.activity.title ?? selectedNode.activity.title,
      currentTimeLabel: active.isMoving
          ? _moveTimeLabel(previousNode, nextNode)
          : _timeRange(currentNode?.activity ?? selectedNode.activity),
      nextTitle:
          nextNode?.activity.title ?? '\u6700\u7d42\u30b9\u30dd\u30c3\u30c8',
      nextTimeLabel: nextNode == null ? '--:--' : _timeRange(nextNode.activity),
      detailTitle: selectedNode.activity.title,
      detailDescription: selectedNode.activity.notes.isEmpty
          ? selectedNode.day.summary
          : selectedNode.activity.notes,
      mapCenter: selectedIndex == null
          ? currentPoint
          : routePoints[displayIndex],
      routePoints: routePoints,
      markers: markers,
    );
  }
}

class _ActivePosition {
  const _ActivePosition({
    required this.displayIndex,
    required this.previousIndex,
    required this.currentIndex,
    required this.nextIndex,
    required this.isMoving,
  });

  final int displayIndex;
  final int? previousIndex;
  final int? currentIndex;
  final int? nextIndex;
  final bool isMoving;
}

class _MapMarkerData {
  const _MapMarkerData({
    required this.point,
    required this.label,
    required this.color,
    required this.icon,
  });

  final LatLng point;
  final String label;
  final Color color;
  final IconData icon;
}

class _TravelNode {
  const _TravelNode({required this.day, required this.activity});

  final ItineraryDay day;
  final ItineraryActivity activity;

  static List<_TravelNode> fromDetail(ItineraryDetail detail) {
    return [
      for (final day in detail.days)
        for (final activity in day.activities)
          _TravelNode(day: day, activity: activity),
    ]..sort((left, right) {
      final leftDate = left.activity.startsAt ?? left.day.date;
      final rightDate = right.activity.startsAt ?? right.day.date;
      return leftDate.compareTo(rightDate);
    });
  }
}

_ActivePosition _resolveActiveIndex(List<_TravelNode> nodes, DateTime now) {
  for (var index = 0; index < nodes.length; index += 1) {
    final activity = nodes[index].activity;
    final startsAt = activity.startsAt;
    final endsAt = activity.endsAt;
    if (startsAt != null && endsAt != null) {
      if (!now.isBefore(startsAt) && now.isBefore(endsAt)) {
        return _ActivePosition(
          displayIndex: index,
          previousIndex: index == 0 ? null : index - 1,
          currentIndex: index,
          nextIndex: index + 1 < nodes.length ? index + 1 : null,
          isMoving: false,
        );
      }
      if (now.isBefore(startsAt)) {
        return _ActivePosition(
          displayIndex: index,
          previousIndex: index == 0 ? null : index - 1,
          currentIndex: null,
          nextIndex: index,
          isMoving: true,
        );
      }
    }
  }

  final previousIndex = nodes.lastIndexWhere((node) {
    final startsAt = node.activity.startsAt;
    return startsAt == null || !now.isBefore(startsAt);
  });
  final nextIndex = previousIndex < 0 ? 0 : previousIndex + 1;
  final hasNext = nextIndex < nodes.length;
  return _ActivePosition(
    displayIndex: hasNext ? nextIndex : nodes.length - 1,
    previousIndex: previousIndex < 0 ? null : previousIndex,
    currentIndex: hasNext ? null : nodes.length - 1,
    nextIndex: hasNext ? nextIndex : null,
    isMoving: hasNext,
  );
}

LatLng _pointForNode(
  _TravelNode node,
  int index,
  int total,
  String destination,
) {
  final base = _basePointForDestination(destination);
  final radius = 0.006 + math.min(total, 8) * 0.00055;
  final angle = (index / math.max(total, 1)) * math.pi * 2 - math.pi / 2;
  final jitter = (node.activity.title.hashCode % 90) / 100000;
  return LatLng(
    base.latitude + math.sin(angle) * radius + jitter,
    base.longitude + math.cos(angle) * radius - jitter,
  );
}

LatLng _basePointForDestination(String destination) {
  if (destination.contains('江戸川')) return const LatLng(35.7065, 139.8684);
  if (destination.contains('京都')) return const LatLng(35.0116, 135.7681);
  if (destination.contains('箱根')) return const LatLng(35.2324, 139.1069);
  if (destination.contains('沖縄')) return const LatLng(26.2124, 127.6809);
  if (destination.toLowerCase().contains('tokyo') ||
      destination.contains('東京')) {
    return const LatLng(35.6812, 139.7671);
  }
  return const LatLng(35.6895, 139.6917);
}

LatLng _midpoint(LatLng left, LatLng right) {
  return LatLng(
    (left.latitude + right.latitude) / 2,
    (left.longitude + right.longitude) / 2,
  );
}

String _formatDate(DateTime value) {
  return '${value.year}/${value.month.toString().padLeft(2, '0')}/'
      '${value.day.toString().padLeft(2, '0')}(${_weekday(value)})';
}

String _formatShortDate(DateTime value) {
  return '${value.month.toString().padLeft(2, '0')}/'
      '${value.day.toString().padLeft(2, '0')}';
}

String _formatTime(DateTime value) {
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}:'
      '${value.second.toString().padLeft(2, '0')}';
}

String _weekday(DateTime value) {
  const labels = [
    '\u6708',
    '\u706b',
    '\u6c34',
    '\u6728',
    '\u91d1',
    '\u571f',
    '\u65e5',
  ];
  return labels[value.weekday - 1];
}

String _timeRange(ItineraryActivity activity) {
  final start = activity.startsAt == null
      ? null
      : _formatHourMinute(activity.startsAt!);
  final end = activity.endsAt == null
      ? null
      : _formatHourMinute(activity.endsAt!);
  if (start == null && end == null) return '--:--';
  if (end == null) return start!;
  return '$start - $end';
}

String _moveTimeLabel(_TravelNode? previous, _TravelNode? next) {
  final start = previous?.activity.endsAt;
  final end = next?.activity.startsAt;
  if (start == null && end == null) return '--:--';
  if (start == null) return _formatHourMinute(end!);
  if (end == null) return _formatHourMinute(start);
  return '${_formatHourMinute(start)} - ${_formatHourMinute(end)}';
}

String _formatHourMinute(DateTime value) {
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}

BoxDecoration _panelDecoration(ColorScheme colors) {
  return BoxDecoration(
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
  );
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
