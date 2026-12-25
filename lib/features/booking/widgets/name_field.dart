import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// Underlined text field for the name on the reservation.
class NameField extends StatefulWidget {
  const NameField({super.key, required this.draft});
  final BookingDraft draft;

  @override
  State<NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<NameField> {
  late final TextEditingController _c = TextEditingController(
    text: widget.draft.name,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    onChanged: widget.draft.setName,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.done,
    cursorColor: AppColors.accent,
    style: AppText.body(size: 17, weight: FontWeight.w600),
    decoration: InputDecoration(
      hintText: 'Name on the reservation',
      hintStyle: AppText.body(size: 17, color: AppColors.textDim),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.accent),
      ),
    ),
  );
}
