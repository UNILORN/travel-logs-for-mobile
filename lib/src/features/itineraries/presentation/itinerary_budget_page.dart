import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/presentation/itinerary_detail_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';

class ItineraryBudgetPage extends ConsumerWidget {
  const ItineraryBudgetPage({super.key, required this.itineraryId});

  final String itineraryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final detailAsync = ref.watch(itineraryDetailProvider(itineraryId));

    return Scaffold(
      appBar: AppBar(title: Text(isJapanese ? '予算' : 'Budget')),
      bottomNavigationBar: ItineraryDetailBottomNavigation(
        itineraryId: itineraryId,
        currentTab: ItineraryDetailTab.budget,
      ),
      body: detailAsync.when(
        data: (detail) {
          if (detail == null) {
            return Center(
              child: Text(l10n.userFacingError('Itinerary not found.')),
            );
          }
          return ItineraryBudgetView(detail: detail);
        },
        error: (error, stackTrace) =>
            Center(child: Text(l10n.userFacingError(error))),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class ItineraryBudgetView extends StatelessWidget {
  const ItineraryBudgetView({super.key, required this.detail});

  final ItineraryDetail detail;

  @override
  Widget build(BuildContext context) {
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final colorScheme = Theme.of(context).colorScheme;
    final activityCount = detail.days.fold<int>(
      0,
      (sum, day) => sum + day.activities.length,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.itinerary.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  isJapanese
                      ? '${detail.itinerary.destination} / ${detail.days.length}日程 / $activityCount件の予定'
                      : '${detail.itinerary.destination} / ${detail.days.length} days / $activityCount activities',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  isJapanese ? '予算情報は未設定です' : 'Budget is not set yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  isJapanese
                      ? '旅程詳細の予算タブとして分離しました。今後、交通費・宿泊費・食費などの入力先をここに集約できます。'
                      : 'This dedicated budget tab is ready for transport, lodging, food, and other trip costs.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
