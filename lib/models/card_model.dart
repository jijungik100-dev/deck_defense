import 'package:equatable/equatable.dart';

enum CardType { attack, buff, defense, aoe }

enum TargetType { singleEnemy, allEnemiesInLane, allEnemies, ally, self }

class CardModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final int cost;
  final CardType type;
  final TargetType targetType;
  final int value; // damage or buff amount
  final int level;

  const CardModel({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.type,
    required this.targetType,
    required this.value,
    this.level = 1,
  });

  CardModel copyWith({int? level, int? value, int? cost}) {
    return CardModel(
      id: id,
      name: name,
      description: description,
      cost: cost ?? this.cost,
      type: type,
      targetType: targetType,
      value: value ?? this.value,
      level: level ?? this.level,
    );
  }

  @override
  List<Object?> get props => [id, level];

  // --- 기본 카드 풀 ---
  static List<CardModel> get defaultCardPool => [
        const CardModel(
          id: 'arrow_shot',
          name: '화살 사격',
          description: '적 한 명에게 3 데미지',
          cost: 1,
          type: CardType.attack,
          targetType: TargetType.singleEnemy,
          value: 3,
        ),
        const CardModel(
          id: 'heavy_strike',
          name: '강타',
          description: '적 한 명에게 7 데미지',
          cost: 2,
          type: CardType.attack,
          targetType: TargetType.singleEnemy,
          value: 7,
        ),
        const CardModel(
          id: 'fireball',
          name: '파이어볼',
          description: '같은 레인의 모든 적에게 5 데미지',
          cost: 3,
          type: CardType.aoe,
          targetType: TargetType.allEnemiesInLane,
          value: 5,
        ),
        const CardModel(
          id: 'volley',
          name: '일제 사격',
          description: '모든 적에게 2 데미지',
          cost: 4,
          type: CardType.aoe,
          targetType: TargetType.allEnemies,
          value: 2,
        ),
        const CardModel(
          id: 'shield_wall',
          name: '방벽',
          description: '이번 턴 받는 피해 3 감소',
          cost: 2,
          type: CardType.defense,
          targetType: TargetType.self,
          value: 3,
        ),
        const CardModel(
          id: 'quick_shot',
          name: '속사',
          description: '적 한 명에게 2 데미지 (코스트 최소)',
          cost: 1,
          type: CardType.attack,
          targetType: TargetType.singleEnemy,
          value: 2,
        ),
        const CardModel(
          id: 'power_up',
          name: '강화',
          description: '이번 턴 카드 효과 +2',
          cost: 1,
          type: CardType.buff,
          targetType: TargetType.self,
          value: 2,
        ),
        const CardModel(
          id: 'thunder_bolt',
          name: '번개',
          description: '적 한 명에게 10 데미지',
          cost: 3,
          type: CardType.attack,
          targetType: TargetType.singleEnemy,
          value: 10,
        ),
        const CardModel(
          id: 'ice_lance',
          name: '얼음 창',
          description: '적 한 명에게 4 데미지 후 1턴 이동 불가',
          cost: 2,
          type: CardType.attack,
          targetType: TargetType.singleEnemy,
          value: 4,
        ),
        const CardModel(
          id: 'meteor',
          name: '운석 낙하',
          description: '모든 적에게 6 데미지',
          cost: 5,
          type: CardType.aoe,
          targetType: TargetType.allEnemies,
          value: 6,
        ),
      ];
}
