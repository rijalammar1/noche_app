import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/camera_rig.dart';
import 'package:nocturne/features/venue3d/scene_renderer.dart';
import 'package:nocturne/features/venue3d/venue_scene.dart';
import 'package:nocturne/features/venue3d/viewer_controller.dart';
import 'package:nocturne/features/venue3d/viewer_overlays.dart';

/// Interactive 3D floor plan: orbit (1 finger), zoom + pan (2 fingers), tap a
/// table or its chip to select. [controller] switches to first-person view from
/// a table. The camera easing lives in [CameraRig].
class VenueViewer extends StatefulWidget {
  const VenueViewer({
    super.key,
    required this.tables,
    required this.states,
    required this.selectedId,
    required this.onTableTap,
    required this.openCount,
    required this.controller,
    this.partySize = 4,
  });
  final List<VenueTable> tables;
  final Map<String, TableState> states;
  final String? selectedId;
  final ValueChanged<String> onTableTap;
  final int openCount;
  final VenueViewerController controller;
  final int partySize;

  @override
  State<VenueViewer> createState() => _VenueViewerState();
}

class _VenueViewerState extends State<VenueViewer>
    with SingleTickerProviderStateMixin {
  late final SceneRenderer _renderer = SceneRenderer(VenueScene(widget.tables));
  final CameraRig _rig = CameraRig();
  late final Ticker _ticker;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);

  Duration _last = Duration.zero;
  double _time = 0;
  Size _size = Size.zero;
  String? _preset = 'Overview';
  bool _hint = true;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPovChanged);
    _ticker = createTicker(_onTick)..start();
    Future<void>.delayed(const Duration(milliseconds: 550), () {
      if (mounted) setState(() => _ready = true);
    });
    Future<void>.delayed(const Duration(seconds: 6), () {
      if (mounted && _hint) setState(() => _hint = false);
    });
  }

  @override
  void didUpdateWidget(VenueViewer old) {
    super.didUpdateWidget(old);
    final id = widget.selectedId;
    if (id != null && id != old.selectedId && !_rig.pov) {
      _rig.focusTable(widget.tables.firstWhere((t) => t.id == id));
      _preset = null;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPovChanged);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onPovChanged() {
    final id = widget.controller.povTableId;
    if (id == null) {
      _rig.exitPov();
    } else {
      _rig.enterPov(widget.tables.firstWhere((t) => t.id == id));
    }
    setState(() {
      _preset = null;
      _hint = false;
    });
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _time = elapsed.inMicroseconds / 1e6;
    _rig.tick(dt < 0.05 ? dt : 0.05, _time);
    _frame.value++;
  }

  void _onScaleStart() {
    _rig.beginGesture();
    if (_preset != null || _hint) {
      setState(() {
        _preset = null;
        _hint = false;
      });
    }
  }

  void _onTapUp(Offset at) {
    if (_rig.pov) return; // in first person, taps do nothing
    final id = _renderer.pick(at, _size, _rig.cam);
    if (id != null) widget.onTableTap(id);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      _size = Size(c.maxWidth, c.maxHeight);
      final povId = widget.controller.povTableId;
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => _onScaleStart(),
              onScaleUpdate: _rig.updateGesture,
              onTapUp: (d) => _onTapUp(d.localPosition),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ScenePainter(this),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 12,
            right: 12,
            child: povId != null
                ? _PovHud(tableId: povId)
                : Row(
                    children: [
                      Expanded(
                        child: CameraPresetBar(
                          active: _preset,
                          onSelect: (name) => setState(() {
                            _preset = name;
                            _rig.applyPreset(name);
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),
                      LiveBadge(
                        open: widget.openCount,
                        total: widget.tables.length,
                      ),
                    ],
                  ),
          ),
          const Positioned(left: 0, right: 0, bottom: 0, child: TableLegend()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 46,
            child: GestureHint(visible: _hint && povId == null),
          ),
          Positioned.fill(child: WarmUpCover(visible: !_ready)),
        ],
      );
    },
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.s) : super(repaint: s._frame);
  final _VenueViewerState s;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    s._renderer.paint(
      canvas,
      size,
      s._rig.cam,
      s._time,
      s.widget.states,
      s.widget.selectedId,
      partySize: s.widget.partySize,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}

/// Shown instead of the camera presets while looking from a table.
class _PovHud extends StatelessWidget {
  const _PovHud({required this.tableId});
  final String tableId;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.bg.o(0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.accent.o(0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.eye, size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              'VIEW FROM $tableId',
              style: AppText.label(color: AppColors.text),
            ),
          ],
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          'Drag to look around',
          style: AppText.body(size: 12, color: AppColors.textDim),
        ),
      ),
    ],
  );
}
