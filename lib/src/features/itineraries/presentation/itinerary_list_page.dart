import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/app_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers.dart';
import '../providers.dart';

class ItineraryListPage extends ConsumerWidget {
  const ItineraryListPage({super.key});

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
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AppTab.itineraries,
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'ai',
            onPressed: () => context.push('/ai/plan'),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.aiPlan),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'new',
            onPressed: () => context.push('/itineraries/new'),
            icon: const Icon(Icons.add),
            label: Text(l10n.newItinerary),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userItinerariesProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (user != null)
              Card(
                child: ListTile(
                  title: Text(user.displayName),
                  subtitle: Text(user.email),
                  leading: CircleAvatar(
                    child: Text(
                      user.displayName.isEmpty ? '?' : user.displayName[0],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            itineraries.when(
              data: (items) {
                if (items.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(l10n.noItineraries),
                    ),
                  );
                }

                return Column(
                  children: items
                      .map(
                        (itinerary) => Card(
                          child: ListTile(
                            title: Text(itinerary.title),
                            subtitle: Text(
                              '${itinerary.destination}\n'
                              '${l10n.dateLabel(itinerary.startDate)} - ${l10n.dateLabel(itinerary.endDate)}',
                            ),
                            isThreeLine: true,
                            trailing: itinerary.canEdit(user?.uid ?? '')
                                ? const Icon(Icons.edit)
                                : const Icon(Icons.remove_red_eye),
                            onTap: () => context.push('/itineraries/${itinerary.id}'),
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
