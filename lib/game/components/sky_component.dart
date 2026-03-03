import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// 하늘 배경 레이어: 석양 그라디언트 + 픽셀 구름
class SkyComponent extends Component {
  final Vector2 screenSize;

  // 픽셀 아트 팔레트
  static const _skyTop = Color(0xFF2D1B4E);
  static const _skyMid = Color(0xFF7B3060);
  static const _skyLow = Color(0xFFBF4E2A);
  static const _horizon = Color(0xFFE8841A);
  static const _cloudLight = Color(0xFFFFE5C8);
  static const _cloudDark = Color(0xFFD4B89A);

  final List<_PixelCloud> _clouds = [];

  SkyComponent({required this.screenSize}) {
    final rnd = Random(42);
    // 구름 위치 고정 (시드 42)
    for (int i = 0; i < 6; i++) {
      _clouds.add(_PixelCloud(
        x: screenSize.x * (0.05 + rnd.nextDouble() * 0.85),
        y: screenSize.y * (0.02 + rnd.nextDouble() * 0.18),
        scale: 0.6 + rnd.nextDouble() * 0.8,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    final W = screenSize.x;
    final H = screenSize.y;
    final horizonY = H * 0.30;

    // --- 하늘 그라디언트 (횡 스트라이프로 구현) ---
    final skyBands = [
      (0.0, _skyTop),
      (0.25, _skyMid),
      (0.60, _skyLow),
      (0.85, _horizon),
      (1.0, _horizon),
    ];

    for (int i = 0; i < skyBands.length - 1; i++) {
      final y0 = horizonY * skyBands[i].$1;
      final y1 = horizonY * skyBands[i + 1].$1;
      final rect = Rect.fromLTWH(0, y0, W, y1 - y0);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [skyBands[i].$2, skyBands[i + 1].$2],
          ).createShader(rect),
      );
    }

    // 지평선 아래 (노을빛)
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, W, H - horizonY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [_horizon, Color(0xFFD4631A)],
        ).createShader(Rect.fromLTWH(0, horizonY, W, H - horizonY)),
    );

    // --- 픽셀 구름 ---
    for (final cloud in _clouds) {
      _drawPixelCloud(canvas, cloud);
    }
  }

  void _drawPixelCloud(Canvas canvas, _PixelCloud cloud) {
    final s = cloud.scale * 8; // 픽셀 블록 크기

    // 구름 패턴 (0=없음, 1=밝음, 2=어두움)
    const pattern = [
      [0, 0, 1, 1, 1, 0, 0],
      [0, 1, 1, 1, 1, 1, 0],
      [1, 1, 1, 1, 1, 1, 1],
      [1, 2, 2, 2, 2, 2, 1],
      [0, 1, 1, 1, 1, 1, 0],
    ];

    for (int row = 0; row < pattern.length; row++) {
      for (int col = 0; col < pattern[row].length; col++) {
        final v = pattern[row][col];
        if (v == 0) continue;
        final color = v == 1 ? _cloudLight : _cloudDark;
        canvas.drawRect(
          Rect.fromLTWH(
            cloud.x + col * s - pattern[0].length * s / 2,
            cloud.y + row * s,
            s,
            s,
          ),
          Paint()..color = color,
        );
      }
    }
  }
}

class _PixelCloud {
  final double x, y, scale;
  const _PixelCloud({required this.x, required this.y, required this.scale});
}
