import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/camera.dart';
import 'package:nocturne/features/venue3d/math3d.dart';
import 'package:nocturne/features/venue3d/scene_renderer.dart';
import 'package:nocturne/features/venue3d/table_visuals.dart';
import 'package:nocturne/features/venue3d/venue_scene.dart';

final Map<String, OrbitCamera> _presets = {
  'Overview': OrbitCamera(
    yaw: 0.22,
    pitch: 1.0,
    distance: 40,
    target: const Vec3(0, 0, 1),
  ),
  'Stage': OrbitCamera(
    yaw: 0,
    pitch: 0.5,
    distance: 17,
    target: const Vec3(0, 0.8, -9),
  ),
  'VIP': OrbitCamera(
    yaw: 1.05,
    pitch: 0.62,
    distance: 20,
    target: const Vec3(-8.5, 0, 1.5),
  ),
  'Bar': OrbitCamera(
    yaw: -1.05,
    pitch: 0.62,
    distance: 20,
    target: const Vec3(9.5, 0, 4),
  ),
};

/// Interactive 3D floor plan: orbit (1 finger), zoom + pan (2 fingers), tap a
/// table or its chip to select. Camera motion is critically damped toward a
/// goal camera, so gestures, presets and table focus all share one easing path.
class VenueViewer extends StatefulWidget {
  const VenueViewer({
    super.key,
    required this.tables,
    required this.states,
    required this.selectedId,
    required this.onTableTap,
    required this.openCount,
  });
  final List<VenueTable> tables;
  final Map<String, TableState> states;
  final String? selectedId;
  final ValueChanged<String> onTableTap;
  final int openCount;

  @override
  State<VenueViewer> createState() => _VenueViewerState();
}

class _VenueViewerState extends State<VenueViewer>
    with SingleTickerProviderStateMixin {
  /// Seconds of slow easing at the start, so the camera visibly flies in.
  static const _flyInSeconds = 1.6;

  late final VenueScene _scene = VenueScene(widget.tables);
  late final SceneRenderer _renderer = SceneRenderer(_scene);

  // Starts high and far, then eases down to the Overview preset (the goal).
  final OrbitCamera _cam = OrbitCamera(
    yaw: -0.7,
    pitch: 1.35,
    distance: 62,
    target: const Vec3(0, 0, 4),
  );
  final OrbitCamera _goal = _presets['Overview']!.clone();

  late final Ticker _ticker;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double _time = 0;
  Size _size = Size.zero;
  String? _preset = 'Overview';
  bool _hint = true;
  bool _ready = false;
  double _lastScale = 1, _lastRotation = 0;

  @override
  void initState() {
    super.initState();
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
    if (id != null && id != old.selectedId) _focus(id);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = math.min(0.05, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    _time = elapsed.inMicroseconds / 1e6;
    // Slow arrival during the fly-in, then snappy for gestures and presets.
    final k = 1 - math.exp(-dt * (_time < _flyInSeconds ? 2.6 : 8));
    _cam.yaw += (_goal.yaw - _cam.yaw) * k;
    _cam.pitch += (_goal.pitch - _cam.pitch) * k;
    _cam.distance += (_goal.distance - _cam.distance) * k;
    _cam.target = Vec3.lerp(_cam.target, _goal.target, k);
    _frame.value++;
  }

  void _focus(String id) {
    final t = widget.tables.firstWhere((t) => t.id == id);
    _goal.target = Vec3(t.x * 0.85, 0, t.z * 0.85);
    _goal.distance = math.min(_goal.distance, 24);
    _preset = null;
  }

  void _pan(Offset delta) {
    final yaw = _goal.yaw;
    final right = Vec3(math.cos(yaw), 0, -math.sin(yaw));
    final fwd = Vec3(-math.sin(yaw), 0, -math.cos(yaw));
    final k = _goal.distance * 0.0016;
    final tx = _goal.target.x - right.x * delta.dx * k + fwd.x * delta.dy * k;
    final tz = _goal.target.z - right.z * delta.dx * k + fwd.z * delta.dy * k;
    _goal.target = Vec3(
      tx.clamp(-11.0, 11.0).toDouble(),
      0,
      tz.clamp(-13.0, 13.0).toDouble(),
    );
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (d.pointerCount >= 2) {
      final ds = d.scale / _lastScale;
      _lastScale = d.scale;
      _goal.distance = (_goal.distance / ds)
          .clamp(OrbitCamera.minDistance, OrbitCamera.maxDistance)
          .toDouble();
      _goal.yaw -= (d.rotation - _lastRotation) * 0.8;
      _lastRotation = d.rotation;
      _pan(d.focalPointDelta);
    } else {
      _goal.yaw -= d.focalPointDelta.dx * 0.008;
      _goal.pitch = (_goal.pitch + d.focalPointDelta.dy * 0.006)
          .clamp(OrbitCamera.minPitch, OrbitCamera.maxPitch)
          .toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _size = Size(c.maxWidth, c.maxHeight);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: (_) {
                  _lastScale = 1;
                  _lastRotation = 0;
                  if (_preset != null || _hint) {
                    setState(() {
                      _preset = null;
                      _hint = false;
                    });
                  }
                },
                onScaleUpdate: _onScaleUpdate,
                onTapUp: (d) {
                  final id = _renderer.pick(d.localPosition, _size, _cam);
                  if (id != null) widget.onTableTap(id);
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _ScenePainter(this),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
            // Top controls
            Positioned(
              top: 8,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final name in _presets.keys)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _CamChip(
                                label: name,
                                active: _preset == name,
                                onTap: () => setState(() {
                                  _preset = name;
                                  _goal.setFrom(_presets[name]!);
                                }),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _LiveBadge(
                    open: widget.openCount,
                    total: widget.tables.length,
                  ),
                ],
              ),
            ),
            // Legend
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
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
                    children: const [
                      _LegendDot(TableState.available, 'Available'),
                      _LegendDot(TableState.held, 'Being held'),
                      _LegendDot(TableState.reserved, 'Reserved'),
                      _LegendDot(TableState.yours, 'Yours'),
                      _LegendDot(TableState.unfit, 'Too small'),
                    ],
                  ),
                ),
              ),
            ),
            // Gesture hint
            Positioned(
              left: 0,
              right: 0,
              bottom: 46,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _hint ? 1 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bg.o(0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        'Drag to orbit · Pinch to zoom · Two fingers to pan',
                        style: AppText.body(
                          size: 11.5,
                          color: AppColors.textDim,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Warm-up cover
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _ready ? 0 : 1,
                  duration: const Duration(milliseconds: 500),
                  child: const ColoredBox(
                    color: AppColors.bg,
                    child: Center(
                      child: EqualizerLoader(color: AppColors.accent, size: 28),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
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
      s._cam,
      s._time,
      s.widget.states,
      s.widget.selectedId,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}

class _CamChip extends StatelessWidget {
  const _CamChip({
    required this.label,
    required this.active,
    required this.onTap,
  });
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

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.state, this.label);
  final TableState state;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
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
      Text(label, style: AppText.body(size: 10.5, color: AppColors.textDim)),
    ],
  );
}

class _LiveBadge extends StatefulWidget {
  const _LiveBadge({required this.open, required this.total});
  final int open, total;
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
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
