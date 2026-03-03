import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../utils/perspective_math.dart';

/// 원근법 그리드 컴포넌트.
/// 각 타일을 사다리꼴(Path)로 그린다.
class PerspectiveGridComponent extends Component with TapCallbacks {
  final PerspectiveMath pm;
  final void Function(int col, int row)? onTileTap;
  final bool showVisuals;

  // 타일 색상 팔레트
  static const _tileGrassEven = Color(0xFF3D7820);
  static const _tileGrassOdd = Color(0xFF2E5E14);
  static const _tileDirtEven = Color(0xFF7A5020);
  static const _tileDirtOdd = Color(0xFF5C3A10);
  static const _tileSpawn = Color(0x884A8B2A);
  static const _tileBase = Color(0x88A0522D);
  static const _gridLine = Color(0x66AAFFAA);
  static const _spawnLine = Color(0xFFCC3333);
  static const _baseLine = Color(0xFFFFAA33);

  PerspectiveGridComponent({required this.pm, this.onTileTap, this.showVisuals = true});

  @override
  void render(Canvas canvas) {
    if (!showVisuals) return;
    _drawLaneHighlights(canvas);
    _drawGridLines(canvas);
  }

  void _drawLaneHighlights(Canvas canvas) {
    // 흙 레인(홀수 row)에 아주 연한 반투명 오버레이
    for (int row = 0; row < PerspectiveMath.rows; row++) {
      if (row % 2 == 0) continue;
      final path = Path();
      final tl = pm.tileQuad(0, row)[0];
      final tr = pm.tileQuad(PerspectiveMath.cols - 1, row)[1];
      final br = pm.tileQuad(PerspectiveMath.cols - 1, row)[2];
      final bl = pm.tileQuad(0, row)[3];
      path
        ..moveTo(tl.dx, tl.dy)
        ..lineTo(tr.dx, tr.dy)
        ..lineTo(br.dx, br.dy)
        ..lineTo(bl.dx, bl.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0x22000000));
    }
  }

  void _drawTiles(Canvas canvas) {
    for (int row = 0; row < PerspectiveMath.rows; row++) {
      for (int col = 0; col < PerspectiveMath.cols; col++) {
        final quad = pm.tileQuad(col, row);
        final path = _quadPath(quad);

        // 레인별 색상: 짝수=잔디, 홀수=흙
        final isGrassLane = row % 2 == 0;
        final isEven = (col + row) % 2 == 0;

        Color tileColor;
        if (col == 0) {
          tileColor = _tileSpawn;
        } else if (col == PerspectiveMath.cols - 1) {
          tileColor = _tileBase;
        } else if (isGrassLane) {
          tileColor = isEven ? _tileGrassEven : _tileGrassOdd;
        } else {
          tileColor = isEven ? _tileDirtEven : _tileDirtOdd;
        }

        canvas.drawPath(path, Paint()..color = tileColor);

        // 타일 내부 잔디/흙 질감
        if (isGrassLane && col > 0 && col < PerspectiveMath.cols - 1) {
          _drawGrassTile(canvas, quad, isEven);
        }
      }
    }
  }

  void _drawGrassTile(Canvas canvas, List<Offset> quad, bool isEven) {
    final cx = (quad[0].dx + quad[1].dx + quad[2].dx + quad[3].dx) / 4;
    final cy = (quad[0].dy + quad[1].dy + quad[2].dy + quad[3].dy) / 4;
    final w = (quad[1].dx - quad[0].dx).abs();
    final h = (quad[3].dy - quad[0].dy).abs();

    // 밝은 점으로 잔디 질감 표현
    final dotColor = isEven
        ? const Color(0xFF5A9A30).withOpacity(0.5)
        : const Color(0xFF4A8A20).withOpacity(0.5);

    for (int i = 0; i < 3; i++) {
      final dx = (i - 1) * w * 0.25;
      canvas.drawRect(
        Rect.fromLTWH(cx + dx - 1, cy - h * 0.1, 2, 2),
        Paint()..color = dotColor,
      );
    }
  }

  void _drawGridLines(Canvas canvas) {
    final linePaint = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;

    // 가로선 (행 경계)
    for (int edge = 0; edge <= PerspectiveMath.rows; edge++) {
      canvas.drawLine(
        Offset(pm.rowLeft(edge), pm.rowY(edge)),
        Offset(pm.rowLeft(edge) + pm.rowWidth(edge), pm.rowY(edge)),
        linePaint,
      );
    }

    // 세로선 (열 경계) - 원근 수렴
    for (int col = 0; col <= PerspectiveMath.cols; col++) {
      final topX = pm.rowLeft(0) + col * pm.rowWidth(0) / PerspectiveMath.cols;
      final botX = pm.rowLeft(PerspectiveMath.rows) + col * pm.rowWidth(PerspectiveMath.rows) / PerspectiveMath.cols;
      canvas.drawLine(
        Offset(topX, pm.rowY(0)),
        Offset(botX, pm.rowY(PerspectiveMath.rows)),
        linePaint,
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final tap = pm.screenToTile(event.localPosition.toOffset());
    if (tap != null) {
      onTileTap?.call(tap.$1, tap.$2);
    }
  }

  Path _quadPath(List<Offset> q) {
    return Path()
      ..moveTo(q[0].dx, q[0].dy)
      ..lineTo(q[1].dx, q[1].dy)
      ..lineTo(q[2].dx, q[2].dy)
      ..lineTo(q[3].dx, q[3].dy)
      ..close();
  }
}
