import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/venue_table.dart';

/// Detail card for the selected table; slides up over the 3D view.
class TableInfoCard extends StatelessWidget {
  const TableInfoCard({
    super.key,
    required this.table,
    required this.guests,
    required this.onClear,
  });
  final VenueTable table;
  final int guests;
  final VoidCallback onClear;

  String get _feel => switch (table.zone) {
    TableZone.vip => 'Private sofa booth with bottle service',
    TableZone.stage => 'High table beside the dance floor',
    TableZone.floor => 'High table on the main floor',
    TableZone.bar => 'High table next to the bar',
  };

  double get _metresToStage {
    final dz = table.z + 13;
    return math.sqrt(table.x * table.x + dz * dz);
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
    decoration: BoxDecoration(
      color: AppColors.bg.o(0.94),
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.accent.o(0.55)),
      boxShadow: [
        BoxShadow(
          color: AppColors.accent.o(0.18),
          blurRadius: 24,
          spreadRadius: -6,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(table.id, style: AppText.display(34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    table.zone.label.toUpperCase(),
                    style: AppText.label(color: AppColors.accent, size: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _feel,
                    style: AppText.body(size: 12.5, color: AppColors.textDim),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClear,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textDim,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(right: 8),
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
              _Stat('TO STAGE', '${_metresToStage.round()} m'),
            ],
          ),
        ),
      ],
    ),
  );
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
        Text(label, style: AppText.label(size: 9.5)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppText.body(
            size: 14,
            weight: FontWeight.w600,
            color: ok ? color : AppColors.danger,
          ),
        ),
      ],
    ),
  );
}
