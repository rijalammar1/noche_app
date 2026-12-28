import 'package:material_ui/material_ui.dart';

/// Horizontal page carousel whose pages shrink and fade as they leave the centre.
class SnapCarousel extends StatefulWidget {
  const SnapCarousel({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
    this.viewportFraction = 0.84,
  });
  final double height, viewportFraction;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<SnapCarousel> createState() => _SnapCarouselState();
}

class _SnapCarouselState extends State<SnapCarousel> {
  late final PageController _pc = PageController(
    viewportFraction: widget.viewportFraction,
  );

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  /// Distance (0..1) of page [i] from the page currently centred.
  double _distance(int i) {
    var page = i.toDouble();
    if (_pc.hasClients && _pc.position.haveDimensions) {
      page = _pc.page ?? page;
    }
    return (page - i).abs().clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: PageView.builder(
      controller: _pc,
      physics: const BouncingScrollPhysics(),
      itemCount: widget.itemCount,
      itemBuilder: (context, i) => AnimatedBuilder(
        animation: _pc,
        builder: (_, child) {
          final d = _distance(i);
          return Transform.scale(
            scale: 1 - d * 0.07,
            child: Opacity(opacity: 1 - d * 0.35, child: child),
          );
        },
        child: widget.itemBuilder(context, i),
      ),
    ),
  );
}
