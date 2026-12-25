import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/booking.dart';

class ReservationsPage extends StatefulWidget {
  const ReservationsPage({super.key});
  @override
  State<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends State<ReservationsPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: deps.bookings,
        builder: (context, _) {
          final list = _past ? deps.bookings.past : deps.bookings.upcoming;
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YOUR NIGHTS', style: AppText.label()),
                      const SizedBox(height: 4),
                      Text('Reservations', style: AppText.display(38)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Pill(
                            label: 'Upcoming',
                            selected: !_past,
                            onTap: () => setState(() => _past = false),
                          ),
                          const SizedBox(width: 8),
                          Pill(
                            label: 'Past',
                            selected: _past,
                            onTap: () => setState(() => _past = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (list.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: kNavClearance),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 36,
                            color: AppColors.textDim,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _past
                                ? 'No past reservations'
                                : 'No upcoming nights yet',
                            style: AppText.body(weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _past
                                ? 'Your history will appear here.'
                                : 'Pick a venue and reserve your first table.',
                            style: AppText.body(
                              size: 13,
                              color: AppColors.textDim,
                            ),
                          ),
                          if (!_past) ...[
                            const SizedBox(height: 18),
                            SecondaryButton(
                              label: 'Discover venues',
                              onPressed: () => deps.tab.value = 0,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, kNavClearance),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => Reveal(
                        index: i,
                        child: _Ticket(booking: list[i]),
                      ),
                      childCount: list.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final cancelled = b.status == BookingStatus.cancelled;
    return PressScale(
      scale: 0.99,
      onTap: () => _showDetails(context, b),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 76,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${b.date.day}',
                      style: AppText.display(
                        36,
                        color: cancelled ? AppColors.textDim : AppColors.text,
                      ),
                    ),
                    Text(
                      monthName(b.date).toUpperCase(),
                      style: AppText.label(size: 10),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(vertical: 14),
                color: AppColors.line,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.clubName,
                        style: AppText.body(size: 17, weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${b.tableTitle} · ${b.time} · ${b.guests} guests',
                        style: AppText.body(size: 13, color: AppColors.textDim),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            b.code,
                            style: AppText.label(
                              color: cancelled
                                  ? AppColors.textDim
                                  : AppColors.gold,
                              size: 11,
                            ),
                          ),
                          const Spacer(),
                          if (cancelled)
                            Text(
                              'CANCELLED',
                              style: AppText.label(
                                color: AppColors.danger,
                                size: 10,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, Booking b) {
    final deps = AppScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(b.clubName, style: AppText.display(36)),
              Text(
                '${dateLabel(b.date)} · ${b.time} · ${b.guests} guests',
                style: AppText.body(color: AppColors.textDim),
              ),
              const SizedBox(height: 16),
              _kv('Code', b.code, AppColors.gold),
              _kv('Name', b.name),
              _kv(
                'Payment',
                b.splitWays > 1
                    ? 'Split ${b.splitWays} ways'
                    : 'Paid by one person',
              ),
              _kv('Table', b.tableTitle),
              _kv('Minimum spend', money(b.minSpend)),
              if (b.order.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('PRE-ORDER', style: AppText.label()),
                for (final l in b.order)
                  _kv('${l.qty} × ${l.name}', money(l.total)),
                if (b.drinksServing != null)
                  _kv('Drinks served at', b.drinksServing!),
                if (b.foodServing != null)
                  _kv('Food served at', b.foodServing!),
                if (b.promoTitle != null)
                  _kv(
                    b.promoTitle!,
                    '− ${money(b.discount)}',
                    AppColors.accent,
                  ),
                _kv('Total', money(b.total), AppColors.gold),
              ],
              if (b.isUpcoming) ...[
                const SizedBox(height: 20),
                SecondaryButton(
                  expand: true,
                  label: 'Cancel reservation',
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    await deps.bookings.cancel(b.id);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v, [Color color = AppColors.text]) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            k,
            style: AppText.body(size: 14, color: AppColors.textDim),
          ),
        ),
        Text(
          v,
          style: AppText.body(size: 14, weight: FontWeight.w600, color: color),
        ),
      ],
    ),
  );
}
