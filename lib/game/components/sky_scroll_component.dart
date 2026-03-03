import 'dart:ui';
import 'package:flame/components.dart';

/// 오른쪽 → 왼쪽으로 무한 스크롤하는 하늘 배경 컴포넌트.
/// 이미지(3584×1184)를 화면 상단 하늘 영역에 맞게 축소 후 반복 타일링.
class SkyScrollComponent extends Component {
  final Vector2 screenSize;

  late Sprite _sprite;
  double _scrollX = 0;

  /// 스크롤 속도 (px/sec, 작을수록 느리게 흐름)
  static const double _speed = 5.0;

  late double _imgW; // 화면에 렌더링될 이미지 너비
  late double _imgH; // 화면에 렌더링될 이미지 높이

  SkyScrollComponent({required this.screenSize});

  @override
  Future<void> onLoad() async {
    _sprite = await Sprite.load('background_sky.png');

    // 하늘 영역: 화면 상단 40% (battle_background_v2의 투명/흰 sky 영역)
    _imgH = screenSize.y * 0.40;
    final ratio = _sprite.srcSize.x / _sprite.srcSize.y; // ≈ 3.03
    _imgW = _imgH * ratio;
  }

  @override
  void update(double dt) {
    _scrollX -= _speed * dt;
    // 이미지 한 장 폭만큼 이동하면 리셋 → 무한 루프
    if (_scrollX <= -_imgW) {
      _scrollX += _imgW;
    }
  }

  @override
  void render(Canvas canvas) {
    // 화면을 채우기 위해 필요한 복사본 수 계산
    final copies = (screenSize.x / _imgW).ceil() + 2;
    for (int i = 0; i < copies; i++) {
      final x = _scrollX + i * _imgW;
      if (x > screenSize.x) break;
      _sprite.render(
        canvas,
        position: Vector2(x, 0),
        size: Vector2(_imgW, _imgH),
      );
    }
  }
}
