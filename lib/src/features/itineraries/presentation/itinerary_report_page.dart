import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/presentation/itinerary_detail_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';

class ItineraryReportPage extends ConsumerWidget {
  const ItineraryReportPage({super.key, required this.itineraryId});

  final String itineraryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final detailAsync = ref.watch(itineraryDetailProvider(itineraryId));

    return Scaffold(
      appBar: AppBar(title: Text(isJapanese ? 'レポート' : 'Report')),
      bottomNavigationBar: ItineraryDetailBottomNavigation(
        itineraryId: itineraryId,
        currentTab: ItineraryDetailTab.report,
      ),
      body: detailAsync.when(
        data: (detail) {
          if (detail == null) {
            return Center(
              child: Text(l10n.userFacingError('Itinerary not found.')),
            );
          }
          return ItineraryReportView(detail: detail);
        },
        error: (error, stackTrace) =>
            Center(child: Text(l10n.userFacingError(error))),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class ItineraryReportView extends StatelessWidget {
  const ItineraryReportView({super.key, required this.detail});

  final ItineraryDetail detail;

  @override
  Widget build(BuildContext context) {
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final activitiesByDay = {
      for (final day in detail.days) day.dayNumber: day.activities.length,
    };
    final maxActivities = activitiesByDay.values.fold<int>(
      0,
      (max, value) => value > max ? value : max,
    );
    final totalActivities = activitiesByDay.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: isJapanese ? '日数' : 'Days',
                value: '${detail.days.length}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: isJapanese ? '予定' : 'Activities',
                value: '$totalActivities',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: isJapanese ? '参加者' : 'Members',
                value: '${detail.members.length}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          isJapanese ? '日別の予定数' : 'Activities by day',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (activitiesByDay.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isJapanese
                    ? '集計できる日程がまだありません。'
                    : 'No daily plan to summarize yet.',
              ),
            ),
          ),
        for (final entry in activitiesByDay.entries)
          _MetricBar(
            label: isJapanese ? '${entry.key}日目' : 'Day ${entry.key}',
            valueLabel: isJapanese ? '${entry.value}件' : '${entry.value}',
            value: entry.value.toDouble(),
            max: maxActivities.toDouble(),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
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
