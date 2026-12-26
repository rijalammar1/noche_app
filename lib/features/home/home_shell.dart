import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/features/discover/discover_page.dart';
import 'package:nocturne/features/events/events_page.dart';
import 'package:nocturne/features/reservations/reservations_page.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = AppScope.of(context).tab;
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (_, index, _) => Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: index,
          children: const [DiscoverPage(), EventsPage(), ReservationsPage()],
        ),
        bottomNavigationBar: _NavBar(index: index, onTap: (i) => tab.value = i),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  // (outline icon, filled icon, label)
  static const _items = [
    (AppIcons.discover, AppIcons.discoverActive, 'Discover'),
    (AppIcons.events, AppIcons.eventsActive, 'Events'),
    (AppIcons.reservations, AppIcons.reservationsActive, 'Reservations'),
  ];

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      // Glass is justified here: content scrolls beneath the bar.
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: Container(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        decoration: BoxDecoration(
          color: AppColors.bg.o(0.78),
          border: const Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: _NavItem(
                  icon: _items[i].$1,
                  activeIcon: _items[i].$2,
                  label: _items[i].$3,
                  selected: index == i,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon, activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.text : AppColors.textDim;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: selected ? 20 : 0,
              height: 2,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(color: AppColors.accent.o(0.6), blurRadius: 8),
                ],
              ),
            ),
            // A new key restarts the pop animation each time the state flips.
            TweenAnimationBuilder<double>(
              key: ValueKey(selected),
              tween: Tween(begin: selected ? 0.7 : 1.0, end: 1.0),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(selected ? activeIcon : icon, size: 24, color: color),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppText.body(
                size: 12,
                weight: FontWeight.w600,
                color: color,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
