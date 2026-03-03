import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/perspective_math.dart';

/// 배경 장식물: 왼쪽 나무, 오른쪽 성벽, 횃불
class SceneryComponent extends Component {
  final Vector2 screenSize;
  final PerspectiveMath pm;

  // 픽셀 아트 팔레트
  static const _trunkDark = Color(0xFF3B2211);
  static const _trunkMid = Color(0xFF5C3A1E);
  static const _trunkLight = Color(0xFF7A4E2D);
  static const _leafDark = Color(0xFF1A3D10);
  static const _leafMid = Color(0xFF2D6B1A);
  static const _leafLight = Color(0xFF4A8B2A);
  static const _stoneDark = Color(0xFF3A3A4A);
  static const _stoneMid = Color(0xFF5A5A6E);
  static const _stoneLight = Color(0xFF7A7A8E);
  static const _torchOrange = Color(0xFFFF8C00);
  static const _torchYellow = Color(0xFFFFD700);
  static const _torchRed = Color(0xFFCC3300);
  static const _grassTop = Color(0xFF3A6B1A);
  static const _grassSide = Color(0xFF2A4A12);

  SceneryComponent({required this.screenSize, required this.pm});

  @override
  void render(Canvas canvas) {
    _drawGrassEdge(canvas);
    _drawLeftTree(canvas);
    _drawRightCastle(canvas);
    _drawTorches(canvas);
  }

  void _drawGrassEdge(Canvas canvas) {
    final W = screenSize.x;
    final groundY = pm.gridBottom;
    final grassH = screenSize.y * 0.08;

    // 화면 하단 잔디 띠
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, W, grassH),
      Paint()..color = _grassSide,
    );
    // 잔디 상단 가장자리
    for (double x = 0; x < W; x += 6) {
      canvas.drawRect(
        Rect.fromLTWH(x, groundY - 3, 4, 5),
        Paint()..color = _grassTop,
      );
    }
  }

  void _drawLeftTree(Canvas canvas) {
    final W = screenSize.x;
    final treeX = W * 0.02;
    final treeTopY = pm.gridTop * 0.15;
    final treeBottomY = pm.gridBottom * 0.85;
    final trunkW = W * 0.06;
    final p = 2.0; // 픽셀 블록 단위

    // ─── 수관 (잎 부분) ───
    // 3겹으로 픽셀 블록 사각형 쌓기
    final leafLayers = [
      (treeTopY, W * 0.17, W * 0.10, _leafLight),
      (treeTopY + W * 0.10, W * 0.20, W * 0.13, _leafMid),
      (treeTopY + W * 0.20, W * 0.16, W * 0.15, _leafDark),
    ];
    for (final (y, w, h, color) in leafLayers) {
      _drawPixelRect(canvas, treeX - w * 0.1, y, w, h, color, p);
    }

    // 수관 하이라이트
    _drawPixelRect(canvas, treeX + W * 0.01, treeTopY + p * 2, W * 0.04, W * 0.04, _leafLight, p);

    // ─── 줄기 ───
    final trunkTopY = treeTopY + W * 0.33;
    final trunkHeight = treeBottomY - trunkTopY;
    _drawPixelRect(canvas, treeX + W * 0.03, trunkTopY, trunkW, trunkHeight, _trunkMid, p);
    // 왼쪽 밝은 면
    _drawPixelRect(canvas, treeX + W * 0.03, trunkTopY, trunkW * 0.3, trunkHeight, _trunkLight, p);
    // 오른쪽 어두운 면
    _drawPixelRect(canvas, treeX + W * 0.07, trunkTopY, trunkW * 0.2, trunkHeight, _trunkDark, p);

    // ─── 뿌리 ───
    _drawPixelRect(canvas, treeX, treeBottomY - p * 2, trunkW + W * 0.04, p * 4, _trunkDark, p);
  }

  void _drawRightCastle(Canvas canvas) {
    final W = screenSize.x;
    final castleX = W * 0.82;
    final castleTopY = pm.gridTop * 0.4;
    final castleH = pm.gridBottom - castleTopY;
    final castleW = W * 0.18;
    final p = 3.0;

    // ─── 성벽 기본 면 ───
    _drawPixelRect(canvas, castleX, castleTopY, castleW, castleH, _stoneMid, p);

    // ─── 성벽 돌 무늬 (벽돌) ───
    int row = 0;
    for (double y = castleTopY + p * 2; y < castleTopY + castleH; y += p * 5) {
      final offsetX = (row % 2 == 0) ? 0.0 : p * 4;
      for (double x = castleX + offsetX; x < castleX + castleW; x += p * 8) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, p * 7, p * 4),
          Paint()..color = _stoneDark,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + p, y + p, p * 5, p * 2),
          Paint()..color = _stoneLight,
        );
      }
      row++;
    }

    // ─── 성벽 흉벽 (crenellations) ───
    final merlonW = p * 5;
    final merlonH = p * 8;
    for (double x = castleX; x < castleX + castleW; x += p * 9) {
      _drawPixelRect(canvas, x, castleTopY - merlonH, merlonW, merlonH, _stoneMid, p);
      // 흉벽 상단 어두운 면
      _drawPixelRect(canvas, x, castleTopY - merlonH, merlonW, p * 2, _stoneDark, p);
    }

    // ─── 왼쪽 테두리 어두운 면 (측면 음영) ───
    _drawPixelRect(canvas, castleX, castleTopY, p * 3, castleH, _stoneDark, p);
  }

  void _drawTorches(Canvas canvas) {
    final W = screenSize.x;
    // 횃불 위치: 좌우 각 2개
    final torchPositions = [
      (W * 0.14, pm.gridTop + (pm.gridBottom - pm.gridTop) * 0.15),
      (W * 0.14, pm.gridTop + (pm.gridBottom - pm.gridTop) * 0.65),
      (W * 0.82, pm.gridTop + (pm.gridBottom - pm.gridTop) * 0.15),
      (W * 0.82, pm.gridTop + (pm.gridBottom - pm.gridTop) * 0.65),
    ];

    for (final (x, y) in torchPositions) {
      _drawTorch(canvas, x, y);
    }
  }

  void _drawTorch(Canvas canvas, double x, double y) {
    final p = 2.5;
    // 손잡이 (막대기)
    canvas.drawRect(Rect.fromLTWH(x, y, p * 2, p * 6), Paint()..color = _trunkMid);
    // 불꽃 (3픽셀 블록)
    canvas.drawRect(Rect.fromLTWH(x - p * 0.5, y - p * 4, p * 3, p * 2), Paint()..color = _torchRed);
    canvas.drawRect(Rect.fromLTWH(x, y - p * 3, p * 2, p * 1.5), Paint()..color = _torchOrange);
    canvas.drawRect(Rect.fromLTWH(x + p * 0.3, y - p * 2, p, p), Paint()..color = _torchYellow);
  }

  void _drawPixelRect(Canvas canvas, double x, double y, double w, double h, Color color, double pixelSize) {
    // 픽셀 블록 단위로 정렬
    final rx = (x / pixelSize).round() * pixelSize;
    final ry = (y / pixelSize).round() * pixelSize;
    final rw = (w / pixelSize).round() * pixelSize;
    final rh = (h / pixelSize).round() * pixelSize;
    canvas.drawRect(Rect.fromLTWH(rx, ry, rw, rh), Paint()..color = color);
  }
}
