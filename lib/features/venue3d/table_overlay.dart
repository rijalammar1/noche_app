import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/scene_projection.dart';
import 'package:nocturne/features/venue3d/table_visuals.dart';
import 'package:nocturne/features/venue3d/venue_scene.dart';

/// Screen-space table markers: floor rings, zone labels and tappable chips.
class TableOverlay {
  TableOverlay(this.scene);
  final VenueScene scene;

  /// Hit areas of the chips drawn in the last frame, keyed by table id.
  final Map<String, Rect> labelRects = {};
  final Map<String, TextPainter> _text = {};
  final Paint _paint = Paint();

  TextPainter _tp(String key, String text, TextStyle style) =>
      _text.putIfAbsent(
        key,
        () => TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
      );

  /// (fill, stroke) opacity for a ring in each table state.
  (double, double) _ringAlpha(TableState st, VenueTable tb, double t) {
    final pulse = math.sin(t * 6);
    return switch (st) {
      TableState.available => (
        0.10,
        0.55 + 0.15 * math.sin(t * 2 + tb.x + tb.z),
      ), // gentle breathing
      TableState.unfit => (0.03, 0.18),
      TableState.held => (0.10 + 0.06 * pulse, 0.5 + 0.3 * pulse),
      TableState.reserved => (0.06, 0.3),
      TableState.yours => (0.16, 0.9),
      TableState.selected => (0.22 + 0.08 * math.sin(t * 4), 1.0),
    };
  }

  void drawRings(
    Canvas canvas,
    SceneProjection proj,
    Map<String, TableState> states,
    double t,
  ) {
    for (final tb in scene.tables) {
      final st = states[tb.id] ?? TableState.available;
      final color = stateColor(st);
      final (fill, stroke) = _ringAlpha(st, tb, t);
      final path = proj.rings[tb.id]!;
      _paint
        ..style = PaintingStyle.fill
        ..color = color.o(fill);
      canvas.drawPath(path, _paint);
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = st == TableState.selected ? 2.6 : 1.6
        ..color = color.o(stroke);
      canvas.drawPath(path, _paint);
      if (st == TableState.selected) _drawRipple(canvas, proj, tb, color, t);
    }
    _paint.style = PaintingStyle.fill;
  }

  void _drawRipple(
    Canvas canvas,
    SceneProjection proj,
    VenueTable tb,
    Color color,
    double t,
  ) {
    final phase = (t * 0.8) % 1.0;
    _paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.o((1 - phase) * 0.55);
    canvas.drawPath(
      projectRing(proj.frame, tb.x, tb.z, ringRadius(tb) * (1 + 0.7 * phase)),
      _paint,
    );
  }

  void drawZoneLabels(Canvas canvas, SceneProjection proj) {
    for (final (text, at) in proj.sceneLabels) {
      final tp = _tp(
        'scene|$text',
        text,
        TextStyle(
          color: Colors.white.o(0.42),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.4,
        ),
      );
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }
  }

  TextPainter _chipText(String id, TableState st) {
    final selected = st == TableState.selected;
    return _tp(
      '$id|${st.index}',
      selected ? '$id · ${scene.byId[id]!.capacity}' : id,
      TextStyle(
        color: selected
            ? Colors.white
            : stateColor(st).o(st == TableState.reserved ? 0.8 : 1),
        fontSize: selected ? 11.5 : 10.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  void drawChips(
    Canvas canvas,
    SceneProjection proj,
    Map<String, TableState> states,
    String? selectedId,
  ) {
    labelRects.clear();
    final order = [...proj.labelOrder];
    if (selectedId != null && order.remove(selectedId)) {
      order.add(selectedId); // selected on top
    }
    for (final id in order) {
      final st = states[id] ?? TableState.available;
      final selected = st == TableState.selected;
      final tp = _chipText(id, st);
      final center = proj.labelPos[id]!;
      final rect = Rect.fromCenter(
        center: center,
        width: tp.width + 16,
        height: 21,
      );
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10.5));
      _paint
        ..style = PaintingStyle.fill
        ..color = selected ? AppColors.accent : AppColors.bg.o(0.82);
      canvas.drawRRect(rr, _paint);
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = stateColor(st).o(0.75);
      canvas.drawRRect(rr, _paint);
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      labelRects[id] = rect.inflate(10);
    }
    _paint.style = PaintingStyle.fill;
  }
}
