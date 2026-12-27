import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue_table.dart';

/// Estimated feel of a table from where it sits (0..1 each).
class _Vibe {
  _Vibe(VenueTable t)
    : stage = (1 - (math.sqrt(t.x * t.x + math.pow(t.z + 13, 2)) - 4) / 22)
          .clamp(0.12, 1.0)
          .toDouble(),
      energy = (1 - math.sqrt(t.x * t.x + math.pow(t.z + 7.5, 2)) / 16)
          .clamp(0.12, 1.0)
          .toDouble(),
      privacy = switch (t.zone) {
        TableZone.vip => 0.92,
        TableZone.bar => 0.5,
        TableZone.stage => 0.3,
        TableZone.floor => 0.22,
      };
  final double stage, energy, privacy;
}

/// Detail card for the selected table; slides up over the 3D view.
class TableInfoCard extends StatelessWidget {
  const TableInfoCard({
    super.key,
    required this.table,
    required this.guests,
    required this.onClear,
    required this.onPov,
  });
  final VenueTable table;
  final int guests;
  final VoidCallback onClear, onPov;

  IconData get _icon => switch (table.zone) {
    TableZone.vip => AppIcons.vip,
    TableZone.stage => AppIcons.stage,
    TableZone.floor => AppIcons.floor,
    TableZone.bar => AppIcons.bar,
  };

  String get _feel => switch (table.zone) {
    TableZone.vip => 'Private sofa booth, bottle service',
    TableZone.stage => 'High table beside the dance floor',
    TableZone.floor => 'High table on the main floor',
    TableZone.bar => 'High table next to the bar',
  };

  @override
  Widget build(BuildContext context) {
    final vibe = _Vibe(table);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bg.o(0.95),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.accent.o(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.o(0.2),
            blurRadius: 28,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.accent, AppColors.accent.o(0)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 0),
            child: Row(
              children: [
                Text(table.id, style: AppText.display(34)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(_icon, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            table.zone.label.toUpperCase(),
                            style: AppText.label(color: AppColors.accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _feel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 12.5,
                          color: AppColors.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClear,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    AppIcons.close,
                    size: 18,
                    color: AppColors.textDim,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                _Stat(
                  'SEATS',
                  'Up to ${table.capacity}',
                  ok: table.capacity >= guests,
                ),
                _Stat(
                  'MIN SPEND',
                  moneyCompact(table.minSpend),
                  color: AppColors.gold,
                ),
                const _Stat('STATUS', 'Held for you', color: AppColors.mint),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Expanded(child: _Meter('STAGE VIEW', vibe.stage)),
                const SizedBox(width: 12),
                Expanded(child: _Meter('ENERGY', vibe.energy)),
                const SizedBox(width: 12),
                Expanded(child: _Meter('PRIVACY', vibe.privacy)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: _PovButton(onTap: onPov, label: 'View from ${table.id}'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
    this.label,
    this.value, {
    this.color = AppColors.text,
    this.ok = true,
  });
  final String label, value;
  final Color color;
  final bool ok;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label()),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w600,
            color: ok ? color : AppColors.danger,
          ),
        ),
      ],
    ),
  );
}

class _Meter extends StatelessWidget {
  const _Meter(this.label, this.value);
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.label()),
      const SizedBox(height: 7),
      ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 4,
            backgroundColor: AppColors.line,
            valueColor: const AlwaysStoppedAnimation(AppColors.accent),
          ),
        ),
      ),
    ],
  );
}

class _PovButton extends StatelessWidget {
  const _PovButton({required this.onTap, required this.label});
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap,
    child: Container(
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accent.o(0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.accent.o(0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.eye, size: 20, color: AppColors.accent),
          const SizedBox(width: 10),
          Text(label, style: AppText.body(size: 15, weight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

/// Compact bar shown while looking from a table, with a way back to the plan.
class PovBar extends StatelessWidget {
  const PovBar({super.key, required this.table, required this.onExit});
  final VenueTable table;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    decoration: BoxDecoration(
      color: AppColors.bg.o(0.95),
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.accent.o(0.5)),
    ),
    child: Row(
      children: [
        const Icon(AppIcons.eye, size: 20, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seat at ${table.id}',
                style: AppText.body(size: 15, weight: FontWeight.w600),
              ),
              Text(
                'Looking at the stage',
                style: AppText.body(size: 12.5, color: AppColors.textDim),
              ),
            ],
          ),
        ),
        PressScale(
          onTap: onExit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: Colors.white.o(0.25)),
            ),
            child: Text(
              'Floor plan',
              style: AppText.body(size: 13.5, weight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
  );
}
