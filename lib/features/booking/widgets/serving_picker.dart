import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// Choose the clock time food or drinks should reach the table.
class ServingPicker extends StatelessWidget {
  const ServingPicker({
    super.key,
    required this.title,
    required this.arrival,
    required this.value,
    required this.onChanged,
  });
  final String title, arrival, value;
  final ValueChanged<String> onChanged;

  static String _offset(int i) {
    if (i == 0) return 'On arrival';
    final minutes = i * 30;
    if (minutes < 60) return '+$minutes min';
    return minutes % 60 == 0 ? '+${minutes ~/ 60} hr' : '+${minutes / 60} hr';
  }

  @override
  Widget build(BuildContext context) {
    final slots = servingSlots(arrival);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppText.label()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < slots.length; i++)
                Pill(
                  label: slots[i],
                  sub: _offset(i),
                  selected: value == slots[i],
                  onTap: () => onChanged(slots[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
