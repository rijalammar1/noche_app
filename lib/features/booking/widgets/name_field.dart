import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// Name on the reservation: icon, glow on focus, green tick once filled in.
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
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: focused ? AppColors.accent : AppColors.line),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: AppColors.accent.o(0.18),
                  blurRadius: 18,
                  spreadRadius: -6,
                ),
              ]
            : const [],
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.person,
            size: 20,
            color: focused ? AppColors.accent : AppColors.textDim,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _c,
              focusNode: _focus,
              onChanged: widget.draft.setName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              cursorColor: AppColors.accent,
              style: AppText.body(size: 17, weight: FontWeight.w600),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Name on the reservation',
                hintStyle: AppText.body(size: 17, color: AppColors.textDim),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: widget.draft.hasName
                ? const Icon(
                    AppIcons.checkCircle,
                    key: ValueKey('ok'),
                    size: 20,
                    color: AppColors.mint,
                  )
                : const SizedBox(key: ValueKey('empty'), width: 20),
          ),
        ],
      ),
    );
  }
}
