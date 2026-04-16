import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_controller.dart';
import '../../auth/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(appLocaleProvider);
    final user = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      bottomNavigationBar: const MainBottomNavigation(
        currentTab: MainTab.itineraries,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.languageSectionTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.languageSectionDescription),
                  const SizedBox(height: 16),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment<String>(
                        value: 'ja',
                        label: Text(l10n.japanese),
                      ),
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text(l10n.english),
                      ),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (selection) {
                      final languageCode = selection.first;
                      ref
                          .read(appLocaleProvider.notifier)
                          .setLocale(Locale(languageCode));
                    },
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.currentLanguageTitle),
                    subtitle: Text(
                      locale.languageCode == 'ja'
                          ? l10n.japanese
                          : l10n.english,
                    ),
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
                  Text(
                    l10n.accountSectionTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (user != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(
                          user.displayName.isEmpty ? '?' : user.displayName[0],
                        ),
                      ),
                      title: Text(user.displayName),
                      subtitle: Text(user.email),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          ref.read(authRepositoryProvider).signOut(),
                      icon: const Icon(Icons.logout),
                      label: Text(l10n.signOut),
                    ),
                  ] else
                    Text(l10n.signInWithGoogle),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
