import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/app_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers.dart';
import '../providers.dart';

class BookshelfPage extends ConsumerWidget {
  const BookshelfPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ref.watch(userTripRecordsProvider);
    final user = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookshelfTitle),
        actions: [
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AppTab.bookshelf,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userTripRecordsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.library_books)),
                title: Text(l10n.savedTravelRecords),
                subtitle: Text(
                  user == null
                      ? l10n.signInToKeepRecords
                      : l10n.completedSessionsFor(user.displayName),
                ),
              ),
            ),
            const SizedBox(height: 12),
            records.when(
              data: (items) {
                if (items.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(l10n.noSavedRecords),
                    ),
                  );
                }

                return Column(
                  children: items
                      .map(
                        (record) => Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.map_outlined),
                            ),
                            title: Text(record.title),
                            subtitle: Text(
                              '${record.destination}\n'
                              '${l10n.dateTimeLabel(record.startedAt)} - ${l10n.dateTimeLabel(record.endedAt)}\n'
                              '${record.distanceMeters.toStringAsFixed(0)} m / ${l10n.durationLabel(record.durationSeconds)}',
                            ),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/bookshelf/${record.id}'),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
              error: (error, stackTrace) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.userFacingError(error)),
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
