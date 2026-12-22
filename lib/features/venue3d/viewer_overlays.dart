import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/camera_rig.dart';
import 'package:nocturne/features/venue3d/table_visuals.dart';

/// Row of camera shortcuts (Overview, Stage, VIP, Bar).
class CameraPresetBar extends StatelessWidget {
  const CameraPresetBar({
    super.key,
    required this.active,
    required this.onSelect,
  });
  final String? active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final name in cameraPresets.keys)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _Chip(
              label: name,
              active: active == name,
              onTap: () => onSelect(name),
            ),
          ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.accent.o(0.16) : AppColors.bg.o(0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: active ? AppColors.accent : AppColors.line),
      ),
      child: Text(
        label,
        style: AppText.body(
          size: 12,
          weight: FontWeight.w600,
          color: active ? AppColors.text : AppColors.textDim,
        ),
      ),
    ),
  );
}

/// Pulsing "x/y open" badge.
class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key, required this.open, required this.total});
  final int open, total;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.bg.o(0.7),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: Tween<double>(begin: 0.35, end: 1).animate(_c),
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.mint,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${widget.open}/${widget.total} open',
          style: AppText.body(size: 12, weight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Colour key for the table states, over a fade at the bottom edge.
class TableLegend extends StatelessWidget {
  const TableLegend({super.key});

  static const _items = [
    (TableState.available, 'Available'),
    (TableState.held, 'Being held'),
    (TableState.reserved, 'Reserved'),
    (TableState.yours, 'Yours'),
    (TableState.unfit, 'Too small'),
  ];

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, AppColors.bg.o(0.9)],
        ),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        children: [
          for (final (state, label) in _items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: stateColor(state),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: AppText.body(size: 10.5, color: AppColors.textDim),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

class GestureHint extends StatelessWidget {
  const GestureHint({super.key, required this.visible});
  final bool visible;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.bg.o(0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Text(
            'Drag to orbit · Pinch to zoom · Two fingers to pan',
            style: AppText.body(size: 11.5, color: AppColors.textDim),
          ),
        ),
      ),
    ),
  );
}

/// Covers the first frames while the scene warms up.
class WarmUpCover extends StatelessWidget {
  const WarmUpCover({super.key, required this.visible});
  final bool visible;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 500),
      child: const ColoredBox(
        color: AppColors.bg,
        child: Center(
          child: EqualizerLoader(color: AppColors.accent, size: 28),
        ),
      ),
    ),
  );
}
