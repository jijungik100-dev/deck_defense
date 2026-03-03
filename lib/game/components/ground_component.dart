import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/perspective_math.dart';

/// 잔디 지면 레이어: 원근 사다리꼴 배경
class GroundComponent extends Component {
  final PerspectiveMath pm;

  static const _grassDark = Color(0xFF2A5210);
  static const _grassMid = Color(0xFF3A7018);
  static const _grassLight = Color(0xFF4D8A24);
  static const _dirtDark = Color(0xFF5C3A12);
  static const _dirtMid = Color(0xFF7A5020);

  GroundComponent({required this.pm});

  @override
  void render(Canvas canvas) {
    _drawGrassField(canvas);
    _drawLaneStripes(canvas);
  }

  void _drawGrassField(Canvas canvas) {
    // 그리드보다 약간 넓은 잔디 기반
    final extraPad = pm.screenWidth * 0.04;

    // 전체 잔디 영역 (그리드보다 약간 크게)
    final path = Path()
      ..moveTo(pm.rowLeft(0) - extraPad, pm.rowY(0) - 8)
      ..lineTo(pm.rowLeft(0) + pm.rowWidth(0) + extraPad, pm.rowY(0) - 8)
      ..lineTo(pm.rowLeft(PerspectiveMath.rows) + pm.rowWidth(PerspectiveMath.rows) + extraPad * 2, pm.rowY(PerspectiveMath.rows) + 8)
      ..lineTo(pm.rowLeft(PerspectiveMath.rows) - extraPad * 2, pm.rowY(PerspectiveMath.rows) + 8)
      ..close();

    canvas.drawPath(path, Paint()..color = _grassMid);

    // 상단 부분 더 밝은 잔디
    final topPath = Path()
      ..moveTo(pm.rowLeft(0) - extraPad, pm.rowY(0) - 8)
      ..lineTo(pm.rowLeft(0) + pm.rowWidth(0) + extraPad, pm.rowY(0) - 8)
      ..lineTo(pm.rowLeft(2) + pm.rowWidth(2) + extraPad, pm.rowY(2))
      ..lineTo(pm.rowLeft(2) - extraPad, pm.rowY(2))
      ..close();
    canvas.drawPath(topPath, Paint()..color = _grassLight);

    // 잔디 상단 가장자리 픽셀 터치
    _drawGrassEdge(canvas);
  }

  void _drawGrassEdge(Canvas canvas) {
    // 그리드 상단 가장자리에 잔디 프린지 효과
    final y = pm.rowY(0) - 6;
    final left = pm.rowLeft(0) - pm.screenWidth * 0.03;
    final right = left + pm.rowWidth(0) + pm.screenWidth * 0.06;
    for (double x = left; x < right; x += 5) {
      final h = (x % 10 < 5) ? 4.0 : 7.0;
      canvas.drawRect(
        Rect.fromLTWH(x, y - h, 3, h + 2),
        Paint()..color = _grassLight,
      );
    }
  }

  void _drawLaneStripes(Canvas canvas) {
    // 레인 사이마다 흙길 느낌 (홀수 레인)
    for (int r = 0; r < PerspectiveMath.rows; r++) {
      if (r % 2 == 1) {
        // 흙 레인
        final path = _laneFullPath(r);
        canvas.drawPath(path, Paint()..color = _dirtMid);

        // 흙 질감 픽셀
        _drawDirtTexture(canvas, r);
      }
    }
  }

  Path _laneFullPath(int row) {
    return Path()
      ..moveTo(pm.rowLeft(row), pm.rowY(row))
      ..lineTo(pm.rowLeft(row) + pm.rowWidth(row), pm.rowY(row))
      ..lineTo(pm.rowLeft(row + 1) + pm.rowWidth(row + 1), pm.rowY(row + 1))
      ..lineTo(pm.rowLeft(row + 1), pm.rowY(row + 1))
      ..close();
  }

  void _drawDirtTexture(Canvas canvas, int row) {
    final rL = pm.rowLeft(row);
    final rR = rL + pm.rowWidth(row);
    final y = pm.rowY(row);
    final rowH = pm.rowY(row + 1) - y;

    for (double px = rL + 10; px < rR - 10; px += 18) {
      for (double py = y + 3; py < y + rowH - 3; py += 10) {
        canvas.drawRect(
          Rect.fromLTWH(px, py, 4, 2),
          Paint()..color = _dirtDark,
        );
      }
    }
  }
}
