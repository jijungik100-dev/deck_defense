import 'package:flutter/material.dart';

/// 원근법 그리드의 좌표 계산 유틸리티.
/// 기준 해상도 584×1298, 오른쪽 맨위를 (0,0)으로 한 사용자 좌표를 표준 좌표로 변환:
///   왼쪽위  (480,452) → (104, 452)
///   오른쪽위(138,452) → (446, 452)
///   왼쪽아래(532,854) → ( 52, 854)
///   오른쪽아래(60,854)→ (524, 854)
class PerspectiveMath {
  final double screenWidth;
  final double screenHeight;

  static const int cols = 7;
  static const int rows = 5;

  late final double gridTop;
  late final double gridBottom;
  late final double topWidth;
  late final double bottomWidth;
  late final double _leftTop;    // 그리드 상단 좌측 x
  late final double _leftBottom; // 그리드 하단 좌측 x

  PerspectiveMath({required this.screenWidth, required this.screenHeight}) {
    gridTop     = screenHeight * 0.3482; // 452/1298
    gridBottom  = screenHeight * 0.6580; // 854/1298
    _leftTop    = screenWidth  * 0.1781; // 104/584
    _leftBottom = screenWidth  * 0.0890; // 52/584
    topWidth    = screenWidth  * 0.5856; // 342/584
    bottomWidth = screenWidth  * 0.8082; // 472/584
  }

  // edge = 0 (상단) ~ rows (하단)
  double rowWidth(int edge) {
    final t = edge / rows;
    return topWidth + (bottomWidth - topWidth) * t;
  }

  /// 왼쪽 x 좌표: 상단↔하단 선형 보간
  double rowLeft(int edge) {
    final t = edge / rows;
    return _leftTop + (_leftBottom - _leftTop) * t;
  }

  double rowY(int edge) {
    final t = edge / rows;
    return gridTop + (gridBottom - gridTop) * t;
  }

  /// 타일 (col, row)의 4개 꼭짓점 [TL, TR, BR, BL]
  List<Offset> tileQuad(int col, int row) {
    final topL = rowLeft(row);
    final topW = rowWidth(row);
    final botL = rowLeft(row + 1);
    final botW = rowWidth(row + 1);

    final tileTopW = topW / cols;
    final tileBotW = botW / cols;

    return [
      Offset(topL + col * tileTopW, rowY(row)),
      Offset(topL + (col + 1) * tileTopW, rowY(row)),
      Offset(botL + (col + 1) * tileBotW, rowY(row + 1)),
      Offset(botL + col * tileBotW, rowY(row + 1)),
    ];
  }

  /// 타일 중심 좌표
  Offset tileCenter(int col, int row) {
    final q = tileQuad(col, row);
    return Offset(
      (q[0].dx + q[1].dx + q[2].dx + q[3].dx) / 4,
      (q[0].dy + q[1].dy + q[2].dy + q[3].dy) / 4,
    );
  }

  /// row 기준 타일 너비 (적 크기 계산용)
  double tileCenterWidth(int row) {
    return (rowWidth(row) + rowWidth(row + 1)) / 2 / cols;
  }

  /// 화면 좌표 → 타일 (col, row), 그리드 밖이면 null
  (int col, int row)? screenToTile(Offset pos) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (_pointInQuad(pos, tileQuad(c, r))) return (c, r);
      }
    }
    return null;
  }

  bool _pointInQuad(Offset p, List<Offset> q) {
    final path = Path()
      ..moveTo(q[0].dx, q[0].dy)
      ..lineTo(q[1].dx, q[1].dy)
      ..lineTo(q[2].dx, q[2].dy)
      ..lineTo(q[3].dx, q[3].dy)
      ..close();
    return path.contains(p);
  }
}
