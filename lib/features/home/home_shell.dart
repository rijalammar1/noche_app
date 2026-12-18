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
        body: IndexedStack(index: index, children: const [DiscoverPage(), EventsPage(), ReservationsPage()]),
        bottomNavigationBar: _NavBar(index: index, onTap: (i) => tab.value = i),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;
  static const _items = [
    (Icons.nightlife_outlined, Icons.nightlife_rounded, 'Discover'),
    (Icons.local_activity_outlined, Icons.local_activity_rounded, 'Events'),
    (Icons.confirmation_number_outlined, Icons.confirmation_number_rounded, 'Reservations'),
  ];

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          // Glass is justified here: content scrolls beneath the bar.
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            decoration: BoxDecoration(color: AppColors.bg.o(0.78), border: const Border(top: BorderSide(color: AppColors.line))),
            child: Row(children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: SizedBox(
                      height: 62,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          width: index == i ? 20 : 0,
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: [BoxShadow(color: AppColors.accent.o(0.6), blurRadius: 8)],
                          ),
                        ),
                        Icon(index == i ? _items[i].$2 : _items[i].$1, size: 22, color: index == i ? AppColors.text : AppColors.textDim),
                        const SizedBox(height: 3),
                        Text(_items[i].$3, style: AppText.body(size: 10.5, weight: FontWeight.w600, color: index == i ? AppColors.text : AppColors.textDim)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}
