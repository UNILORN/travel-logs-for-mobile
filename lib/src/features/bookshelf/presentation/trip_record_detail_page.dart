import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../providers.dart';

class TripRecordDetailPage extends ConsumerWidget {
  const TripRecordDetailPage({super.key, required this.recordId});

  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detailAsync = ref.watch(tripRecordDetailProvider(recordId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.recordDetailTitle)),
      body: detailAsync.when(
        data: (detail) {
          if (detail == null) {
            return Center(child: Text(l10n.recordNotFound));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  title: Text(detail.record.title),
                  subtitle: Text(
                    '${detail.record.destination}\n'
                    '${l10n.dateTimeLabel(detail.record.startedAt)} - ${l10n.dateTimeLabel(detail.record.endedAt)}',
                  ),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 12),
              ...detail.sessions.map(
                (session) => Card(
                  child: ExpansionTile(
                    title: Text(
                      '${l10n.transportLabel(session.transportLabel)} ・ ${session.distanceMeters.toStringAsFixed(0)} m',
                    ),
                    subtitle: Text(
                      '${l10n.dateTimeLabel(session.startedAt)} - ${l10n.dateTimeLabel(session.endedAt)}',
                    ),
                    children: [
                      ListTile(
                        title: Text(l10n.summary),
                        subtitle: Text(
                          l10n.recordedPointsSummary(
                            session.points.length,
                            session.durationSeconds,
                          ),
                        ),
                      ),
                      ...session.points
                          .take(10)
                          .map(
                            (point) => ListTile(
                              dense: true,
                              title: Text(
                                '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
                              ),
                              subtitle: Text(
                                l10n.dateTimeLabel(point.timestamp),
                              ),
                            ),
                          ),
                      if (session.points.length > 10)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text(
                            l10n.showingFirstPoints(10, session.points.length),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) =>
            Center(child: Text(l10n.userFacingError(error))),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
