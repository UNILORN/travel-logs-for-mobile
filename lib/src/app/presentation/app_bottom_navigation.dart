import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum AppTab { bookshelf, itineraries, navigate, records, settings }

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.currentTab});

  final AppTab currentTab;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            top: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.route_outlined,
                        selectedIcon: Icons.route,
                        selected:
                            currentTab == AppTab.bookshelf ||
                            currentTab == AppTab.itineraries,
                        tooltip: 'Itinerary',
                        onPressed: () => _goToTab(context, AppTab.bookshelf),
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.map_outlined,
                        selectedIcon: Icons.map,
                        selected: currentTab == AppTab.records,
                        tooltip: 'Records',
                        onPressed: () => _goToTab(context, AppTab.records),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -4,
            child: _RecordButton(
              selected: currentTab == AppTab.navigate,
              onPressed: () => _goToTab(context, AppTab.navigate),
            ),
          ),
        ],
      ),
    );
  }

  static void _goToTab(BuildContext context, AppTab tab) {
    switch (tab) {
      case AppTab.bookshelf:
        context.go('/bookshelf');
      case AppTab.itineraries:
        context.go('/itineraries');
      case AppTab.navigate:
        context.go('/navigate');
      case AppTab.records:
        context.go('/records');
      case AppTab.settings:
        context.go('/settings');
    }
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: 44,
        height: 36,
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          selected ? selectedIcon : icon,
          color: selected
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.selected, required this.onPressed});

  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: 'Record',
      selected: selected,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Ink(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFA726), Color(0xFFEF6C00)],
              ),
              border: Border.all(
                color: selected ? Colors.white : colorScheme.surface,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF6C00).withValues(alpha: 0.36),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.location_pin,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }
}
