import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_flow_page.dart';
import 'package:nocturne/features/club/widgets/club_header.dart';
import 'package:nocturne/features/club/widgets/club_sections.dart';

class ClubDetailPage extends StatefulWidget {
  const ClubDetailPage({super.key, required this.club, required this.catalog});
  final Club club;
  final Catalog catalog;

  @override
  State<ClubDetailPage> createState() => _ClubDetailPageState();
}

class _ClubDetailPageState extends State<ClubDetailPage> {
  static const _tabs = ['About', 'Menu', 'Packages', 'Offers'];
  int _tab = 0;

  Club get club => widget.club;

  Widget _section() => switch (_tab) {
    0 => ClubAbout(club: club, catalog: widget.catalog),
    1 => ClubMenu(club: club),
    2 => ClubPackages(club: club),
    _ => ClubOffers(club: club),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomCta(
      title: 'Reserve a table',
      subtitle: 'From ${moneyCompact(club.fromSpend)} minimum spend',
      label: 'Book now',
      onPressed: () => openBooking(context, club, widget.catalog),
    ),
    body: CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        ClubSliverHeader(club: club),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: ClubFacts(club: club),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: UnderlineTabs(
              labels: _tabs,
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Padding(
              key: ValueKey(_tab),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: _section(),
            ),
          ),
        ),
      ],
    ),
  );
}
