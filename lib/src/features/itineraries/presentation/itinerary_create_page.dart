import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';

class ItineraryCreatePage extends StatelessWidget {
  const ItineraryCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      bottomNavigationBar: const MainBottomNavigation(
        currentTab: MainTab.create,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 148,
              title: Text(l10n.createTripTitle),
              foregroundColor: Colors.white,
              backgroundColor: const Color(0xFF001219),
              actions: [
                IconButton(
                  tooltip: l10n.settingsTitle,
                  onPressed: () => context.go('/settings'),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(background: const _CreateHero()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              sliver: SliverList.list(
                children: [
                  _PrimaryActionTile(
                    icon: Icons.auto_awesome,
                    title: l10n.createTripWithAi,
                    subtitle: l10n.createTripWithAiDescription,
                    gradientColors: const [
                      Color(0xFF005F73),
                      Color(0xFF0A9396),
                    ],
                    onTap: () => context.push('/ai/plan'),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.data_object,
                    title: l10n.importTripFromJson,
                    subtitle: l10n.importTripFromJsonDescription,
                    accentColor: const Color(0xFF9B5DE5),
                    onTap: () => context.push('/itineraries/import-json'),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.edit_note,
                    title: l10n.createTripManually,
                    subtitle: l10n.createTripManuallyDescription,
                    accentColor: const Color(0xFFEE9B00),
                    onTap: () => context.push('/itineraries/new'),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.radio_button_checked,
                    title: l10n.recordAction,
                    subtitle: l10n.recordActionDescription,
                    accentColor: const Color(0xFFCA6702),
                    onTap: () => context.push('/navigate'),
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

class _CreateHero extends StatelessWidget {
  const _CreateHero();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF001219), Color(0xFF005F73), Color(0xFF94D2BD)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -34,
            top: 42,
            child: Icon(
              Icons.explore,
              size: 172,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 44),
                Text(
                  context.l10n.createTripHeroDescription,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionTile extends StatelessWidget {
  const _PrimaryActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(colors: gradientColors),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                _ActionIcon(
                  icon: icon,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ActionCopy(
                    title: title,
                    subtitle: subtitle,
                    titleColor: Colors.white,
                    subtitleColor: Colors.white.withValues(alpha: 0.76),
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              _ActionIcon(
                icon: icon,
                backgroundColor: accentColor.withValues(alpha: 0.14),
                foregroundColor: accentColor,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _ActionCopy(
                  title: title,
                  subtitle: subtitle,
                  titleColor: colorScheme.onSurface,
                  subtitleColor: colorScheme.onSurfaceVariant,
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: foregroundColor, size: 28),
    );
  }
}

class _ActionCopy extends StatelessWidget {
  const _ActionCopy({
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.subtitleColor,
  });

  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: titleColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: subtitleColor, height: 1.35),
        ),
      ],
    );
  }
}
