import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers.dart';
import '../providers.dart';

class ItineraryListPage extends ConsumerWidget {
  const ItineraryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itineraries = ref.watch(userItinerariesProvider);
    final user = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My itineraries'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'ai',
            onPressed: () => context.push('/ai/plan'),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('AI plan'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'new',
            onPressed: () => context.push('/itineraries/new'),
            icon: const Icon(Icons.add),
            label: const Text('New itinerary'),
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
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No itineraries yet. Create one manually or let Gemini draft the first trip.',
                      ),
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
                              '${_dateLabel(itinerary.startDate)} - ${_dateLabel(itinerary.endDate)}',
                            ),
                            isThreeLine: true,
                            trailing: itinerary.canEdit(user?.uid ?? '')
                                ? const Icon(Icons.edit)
                                : const Icon(Icons.remove_red_eye),
                            onTap: () =>
                                context.push('/itineraries/${itinerary.id}'),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
              error: (error, stackTrace) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(error.toString()),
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

  static String _dateLabel(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
