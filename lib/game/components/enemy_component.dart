import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../../models/enemy_model.dart';
import '../utils/perspective_math.dart';

/// 픽셀 아트 스타일 적 컴포넌트.
/// 원근 좌표를 기반으로 위치하며, 행(row)에 따라 크기가 달라진다.
class EnemyComponent extends PositionComponent with TapCallbacks {
  EnemyModel model;
  final PerspectiveMath pm;
  final void Function(EnemyComponent)? onTap;

  bool _isSelected = false;
  bool get isSelected => _isSelected;

  EnemyComponent({
    required this.model,
    required this.pm,
    this.onTap,
  }) : super(anchor: Anchor.center);

  void updateModel(EnemyModel newModel) {
    model = newModel;
    _updateSizeAndPosition();
  }

  void setSelected(bool selected) => _isSelected = selected;

  void _updateSizeAndPosition() {
    final tileW = pm.tileCenterWidth(model.lane);
    final s = tileW * 0.75;
    size = Vector2(s, s * 1.2);
    final center = pm.tileCenter(model.col, model.lane);
    position = Vector2(center.dx, center.dy);
  }

  @override
  Future<void> onLoad() async {
    _updateSizeAndPosition();
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final p = w / 16; // 픽셀 단위

    // 선택 테두리
    if (_isSelected) {
      canvas.drawRect(
        Rect.fromLTWH(-p * 2, -p * 2, w + p * 4, h + p * 4),
        Paint()
          ..color = Colors.white.withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = p,
      );
    }

    switch (model.type) {
      case EnemyType.normal:
        _drawZombie(canvas, w, h, p);
      case EnemyType.fast:
        _drawFastRunner(canvas, w, h, p);
      case EnemyType.tank:
        _drawTank(canvas, w, h, p);
      case EnemyType.boss:
        _drawBoss(canvas, w, h, p);
    }

    // HP 바
    _drawHpBar(canvas, w, h, p);
  }

  // ─── 픽셀 아트 좀비 (normal) ───
  void _drawZombie(Canvas canvas, double w, double h, double p) {
    const skinColor = Color(0xFF5A8B3A);
    const skinDark = Color(0xFF3A6020);
    const clothColor = Color(0xFF3A3A5C);
    const clothDark = Color(0xFF252538);

    // 머리
    _px(canvas, w * 0.3, h * 0.05, w * 0.4, h * 0.28, skinColor, p);
    _px(canvas, w * 0.35, h * 0.1, w * 0.1, h * 0.1, skinDark, p); // 눈 왼
    _px(canvas, w * 0.55, h * 0.1, w * 0.1, h * 0.1, skinDark, p); // 눈 오
    _px(canvas, w * 0.35, h * 0.22, w * 0.3, h * 0.06, const Color(0xFFCC2222), p); // 입

    // 몸통
    _px(canvas, w * 0.2, h * 0.33, w * 0.6, h * 0.35, clothColor, p);
    _px(canvas, w * 0.2, h * 0.33, w * 0.25, h * 0.35, clothDark, p); // 그늘

    // 팔 (좌/우 벌어짐)
    _px(canvas, w * 0.0, h * 0.35, w * 0.2, h * 0.12, skinColor, p);
    _px(canvas, w * 0.8, h * 0.38, w * 0.2, h * 0.12, skinColor, p);

    // 다리
    _px(canvas, w * 0.25, h * 0.68, w * 0.2, h * 0.30, clothDark, p);
    _px(canvas, w * 0.55, h * 0.70, w * 0.2, h * 0.28, clothDark, p);
  }

  // ─── 픽셀 아트 질주병 (fast) ───
  void _drawFastRunner(Canvas canvas, double w, double h, double p) {
    const skinColor = Color(0xFFD4905A);
    const capeColor = Color(0xFF8B1A1A);
    const capeDark = Color(0xFF5C1010);
    const legColor = Color(0xFF4A3A20);

    // 망토 (뒤로 날림)
    _px(canvas, w * 0.0, h * 0.3, w * 0.3, h * 0.5, capeDark, p);
    _px(canvas, w * 0.05, h * 0.32, w * 0.25, h * 0.45, capeColor, p);

    // 머리 (작고 앞으로 숙임)
    _px(canvas, w * 0.45, h * 0.05, w * 0.35, h * 0.25, skinColor, p);
    _px(canvas, w * 0.5, h * 0.1, w * 0.08, h * 0.08, const Color(0xFF222222), p); // 눈

    // 몸통 (기울어진)
    _px(canvas, w * 0.3, h * 0.3, w * 0.5, h * 0.32, capeColor, p);

    // 앞으로 내민 팔
    _px(canvas, w * 0.7, h * 0.38, w * 0.3, h * 0.1, skinColor, p);

    // 달리는 다리
    _px(canvas, w * 0.35, h * 0.62, w * 0.18, h * 0.35, legColor, p);
    _px(canvas, w * 0.55, h * 0.55, w * 0.18, h * 0.42, legColor, p);

    // 이동속도 화살표
    for (int i = 0; i < model.moveSpeed; i++) {
      _px(canvas, w * 0.82 + i * p * 2.5, h * 0.42, p * 2, p * 3, const Color(0xFFFFDD00), p);
    }
  }

  // ─── 픽셀 아트 탱커 (tank) ───
  void _drawTank(Canvas canvas, double w, double h, double p) {
    const armorDark = Color(0xFF333355);
    const armorMid = Color(0xFF4A4A70);
    const armorLight = Color(0xFF6868A0);
    const visorColor = Color(0xFF00CCFF);

    // 어깨 갑옷
    _px(canvas, w * 0.05, h * 0.22, w * 0.35, h * 0.2, armorMid, p);
    _px(canvas, w * 0.6, h * 0.22, w * 0.35, h * 0.2, armorMid, p);

    // 투구
    _px(canvas, w * 0.2, h * 0.03, w * 0.6, h * 0.28, armorDark, p);
    _px(canvas, w * 0.25, h * 0.08, w * 0.5, h * 0.2, armorMid, p);
    // 바이저
    _px(canvas, w * 0.3, h * 0.15, w * 0.4, h * 0.1, visorColor, p);

    // 흉갑
    _px(canvas, w * 0.15, h * 0.38, w * 0.7, h * 0.35, armorMid, p);
    _px(canvas, w * 0.2, h * 0.4, w * 0.3, h * 0.3, armorLight, p); // 하이라이트
    _px(canvas, w * 0.15, h * 0.38, w * 0.08, h * 0.35, armorDark, p); // 그늘

    // 다리 갑옷
    _px(canvas, w * 0.2, h * 0.73, w * 0.25, h * 0.25, armorDark, p);
    _px(canvas, w * 0.55, h * 0.73, w * 0.25, h * 0.25, armorDark, p);
  }

  // ─── 픽셀 아트 보스 ───
  void _drawBoss(Canvas canvas, double w, double h, double p) {
    const darkRed = Color(0xFF8B1A1A);
    const brightRed = Color(0xFFCC2222);
    const gold = Color(0xFFFFD700);
    const darkGold = Color(0xFFB8860B);
    const skinDark = Color(0xFF6B2222);
    const crownColor = Color(0xFFFFD700);

    // 왕관
    final crownPoints = [
      Offset(w * 0.2, h * 0.08),
      Offset(w * 0.3, h * 0.0),
      Offset(w * 0.4, h * 0.06),
      Offset(w * 0.5, h * 0.0),
      Offset(w * 0.6, h * 0.06),
      Offset(w * 0.7, h * 0.0),
      Offset(w * 0.8, h * 0.08),
      Offset(w * 0.8, h * 0.16),
      Offset(w * 0.2, h * 0.16),
    ];
    final crownPath = Path()..moveTo(crownPoints[0].dx, crownPoints[0].dy);
    for (final pt in crownPoints.skip(1)) crownPath.lineTo(pt.dx, pt.dy);
    crownPath.close();
    canvas.drawPath(crownPath, Paint()..color = crownColor);

    // 머리
    _px(canvas, w * 0.2, h * 0.15, w * 0.6, h * 0.25, skinDark, p);
    _px(canvas, w * 0.28, h * 0.22, w * 0.14, h * 0.1, const Color(0xFFFF4444), p); // 눈 왼
    _px(canvas, w * 0.58, h * 0.22, w * 0.14, h * 0.1, const Color(0xFFFF4444), p); // 눈 오

    // 거대 몸통
    _px(canvas, w * 0.1, h * 0.40, w * 0.8, h * 0.38, darkRed, p);
    _px(canvas, w * 0.15, h * 0.42, w * 0.35, h * 0.34, brightRed, p); // 하이라이트

    // 금색 장식
    _px(canvas, w * 0.2, h * 0.52, w * 0.6, h * 0.06, gold, p);
    _px(canvas, w * 0.42, h * 0.42, w * 0.06, h * 0.36, darkGold, p); // 중앙 장식

    // 어깨 스파이크
    _px(canvas, w * 0.0, h * 0.38, w * 0.12, h * 0.25, darkRed, p);
    _px(canvas, w * 0.88, h * 0.38, w * 0.12, h * 0.25, darkRed, p);
    _px(canvas, w * 0.04, h * 0.30, w * 0.06, h * 0.1, gold, p); // 스파이크
    _px(canvas, w * 0.9, h * 0.30, w * 0.06, h * 0.1, gold, p);

    // 다리
    _px(canvas, w * 0.18, h * 0.78, w * 0.28, h * 0.20, darkRed, p);
    _px(canvas, w * 0.54, h * 0.78, w * 0.28, h * 0.20, darkRed, p);
  }

  void _drawHpBar(Canvas canvas, double w, double h, double p) {
    final barY = h + p;
    final barH = p * 2.5;

    // 배경
    canvas.drawRect(
      Rect.fromLTWH(0, barY, w, barH),
      Paint()..color = Colors.black54,
    );
    // 현재 HP
    canvas.drawRect(
      Rect.fromLTWH(0, barY, w * model.hpRatio, barH),
      Paint()..color = _hpColor(model.hpRatio),
    );
    // 테두리
    canvas.drawRect(
      Rect.fromLTWH(0, barY, w, barH),
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    // 빙결 표시
    if (model.isFrozen) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = Colors.lightBlue.withOpacity(0.3),
      );
    }
  }

  Color _hpColor(double ratio) {
    if (ratio > 0.6) return const Color(0xFF44CC44);
    if (ratio > 0.3) return const Color(0xFFFFAA00);
    return const Color(0xFFCC2222);
  }

  /// 픽셀 블록 그리기 헬퍼
  void _px(Canvas canvas, double x, double y, double w, double h, Color color, double pixelUnit) {
    final rx = (x / pixelUnit).round() * pixelUnit;
    final ry = (y / pixelUnit).round() * pixelUnit;
    final rw = (w / pixelUnit).round() * pixelUnit;
    final rh = (h / pixelUnit).round() * pixelUnit;
    if (rw <= 0 || rh <= 0) return;
    canvas.drawRect(Rect.fromLTWH(rx, ry, rw, rh), Paint()..color = color);
  }

  @override
  void onTapDown(TapDownEvent event) {
    onTap?.call(this);
  }
}
