import 'package:flutter/material.dart';
import '../models/card_model.dart';

class CardWidget extends StatelessWidget {
  final CardModel card;
  final bool isPlayable;
  final bool isSelected;
  final VoidCallback? onTap;

  // 프레임 이미지 비율에 맞춤 (968×1460 ≈ 0.663)
  static const double cardWidth  = 76.0;
  static const double cardHeight = 115.0;

  const CardWidget({
    super.key,
    required this.card,
    this.isPlayable = true,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isPlayable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: isSelected
            ? Matrix4.translationValues(0, -14, 0)
            : Matrix4.identity(),
        width: cardWidth,
        height: cardHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
          children: [
            // ── 프레임 배경 이미지 ──
            Positioned.fill(
              child: Image.asset(
                _frameAsset(card.type),
                fit: BoxFit.fill,
                color: isPlayable ? null : Colors.grey,
                colorBlendMode: isPlayable ? null : BlendMode.saturation,
              ),
            ),

            // ── 선택 강조 테두리 ──
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFFE566),
                      width: 2.5,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),

            // ── 코스트 숫자 (우측 상단 ⚡ 왼쪽) ──
            Positioned(
              top: 3,
              right: 18,
              child: Text(
                '${card.cost}',
                style: TextStyle(
                  color: isPlayable ? Colors.white : Colors.white54,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  shadows: const [
                    Shadow(color: Colors.black, blurRadius: 3, offset: Offset(0.5, 0.5)),
                  ],
                ),
              ),
            ),

            // ── 카드 아트 아이콘 (중앙 아트 영역) ──
            Positioned(
              top: cardHeight * 0.22,
              left: 0,
              right: 0,
              child: Center(
                child: Icon(
                  _typeIcon(card.type),
                  color: isPlayable ? _iconColor(card.type) : Colors.white24,
                  size: 28,
                  shadows: const [
                    Shadow(color: Colors.black38, blurRadius: 4),
                  ],
                ),
              ),
            ),

            // ── 하단 텍스트: 카드명 + 효과 설명 ──
            Positioned(
              bottom: 6,
              left: 6,
              right: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 카드명
                  Text(
                    card.name,
                    style: TextStyle(
                      color: isPlayable
                          ? const Color(0xFF1A0A00)
                          : Colors.black38,
                      fontSize: 7.0,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 1),
                  // 카드 효과
                  Text(
                    _effectDesc(card),
                    style: TextStyle(
                      color: isPlayable
                          ? const Color(0xFF3A1A00)
                          : Colors.black26,
                      fontSize: 6.0,
                      height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  /// CardType → 프레임 에셋 경로
  String _frameAsset(CardType type) {
    switch (type) {
      case CardType.attack:
        return 'assets/images/big_frame_physical.png';
      case CardType.aoe:
        return 'assets/images/big_frame_magic.png';
      case CardType.defense:
        return 'assets/images/big_frame_item.png';
      case CardType.buff:
        return 'assets/images/big_frame_aid.png';
    }
  }

  IconData _typeIcon(CardType type) {
    switch (type) {
      case CardType.attack:
        return Icons.gps_fixed;
      case CardType.aoe:
        return Icons.local_fire_department;
      case CardType.defense:
        return Icons.shield;
      case CardType.buff:
        return Icons.favorite;
    }
  }

  Color _iconColor(CardType type) {
    switch (type) {
      case CardType.attack:
        return const Color(0xFFCC3322);
      case CardType.aoe:
        return const Color(0xFF7744CC);
      case CardType.defense:
        return const Color(0xFF448844);
      case CardType.buff:
        return const Color(0xFF22AA44);
    }
  }

  /// 카드 효과 설명 텍스트
  String _effectDesc(CardModel card) {
    switch (card.targetType) {
      case TargetType.singleEnemy:
        return '단일 적에게 ${card.value} 피해';
      case TargetType.allEnemiesInLane:
        return '레인 전체에 ${card.value} 피해';
      case TargetType.allEnemies:
        return '모든 적에게 ${card.value} 피해';
      case TargetType.self:
        return card.type == CardType.defense
            ? 'HP ${card.value} 방어막'
            : '공격력 +${card.value} 강화';
      case TargetType.ally:
        return '아군 +${card.value} 강화';
    }
  }
}
