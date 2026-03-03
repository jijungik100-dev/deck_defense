import 'package:equatable/equatable.dart';

enum EnemyType { normal, fast, tank, boss }

class EnemyModel extends Equatable {
  final String id;
  final String name;
  final EnemyType type;
  final int maxHp;
  final int currentHp;
  final int attack;
  final int moveSpeed; // tiles per turn
  final int lane; // 0-4 (세로 5줄)
  final int col; // 0-7 (가로 8칸), 시작은 0
  final bool isFrozen;

  const EnemyModel({
    required this.id,
    required this.name,
    required this.type,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.moveSpeed,
    required this.lane,
    this.col = 0,
    this.isFrozen = false,
  });

  EnemyModel copyWith({
    int? currentHp,
    int? col,
    bool? isFrozen,
  }) {
    return EnemyModel(
      id: id,
      name: name,
      type: type,
      maxHp: maxHp,
      currentHp: currentHp ?? this.currentHp,
      attack: attack,
      moveSpeed: moveSpeed,
      lane: lane,
      col: col ?? this.col,
      isFrozen: isFrozen ?? this.isFrozen,
    );
  }

  bool get isDead => currentHp <= 0;
  bool get hasReachedEnd => col >= 8;
  double get hpRatio => currentHp / maxHp;

  @override
  List<Object?> get props => [id];

  // --- 적 프리셋 팩토리 ---
  static EnemyModel goblin({required String id, required int lane}) =>
      EnemyModel(
        id: id,
        name: '고블린',
        type: EnemyType.normal,
        maxHp: 10,
        currentHp: 10,
        attack: 2,
        moveSpeed: 1,
        lane: lane,
      );

  static EnemyModel fastRunner({required String id, required int lane}) =>
      EnemyModel(
        id: id,
        name: '질주병',
        type: EnemyType.fast,
        maxHp: 6,
        currentHp: 6,
        attack: 1,
        moveSpeed: 2,
        lane: lane,
      );

  static EnemyModel tank({required String id, required int lane}) =>
      EnemyModel(
        id: id,
        name: '철갑병',
        type: EnemyType.tank,
        maxHp: 30,
        currentHp: 30,
        attack: 5,
        moveSpeed: 1,
        lane: lane,
      );

  static EnemyModel boss({required String id, required int lane}) =>
      EnemyModel(
        id: id,
        name: '보스',
        type: EnemyType.boss,
        maxHp: 80,
        currentHp: 80,
        attack: 10,
        moveSpeed: 1,
        lane: lane,
      );
}

// 웨이브 정보
class WaveConfig {
  final int waveNumber;
  final List<EnemyModel> enemies;

  const WaveConfig({required this.waveNumber, required this.enemies});

  // 스테이지별 웨이브 생성
  static List<WaveConfig> forStage(int stage) {
    int id = 0;
    String nextId() => 'e${id++}';

    switch (stage) {
      case 1:
        return [
          WaveConfig(waveNumber: 1, enemies: [
            EnemyModel.goblin(id: nextId(), lane: 0),
            EnemyModel.goblin(id: nextId(), lane: 2),
            EnemyModel.goblin(id: nextId(), lane: 4),
          ]),
          WaveConfig(waveNumber: 2, enemies: [
            EnemyModel.goblin(id: nextId(), lane: 1),
            EnemyModel.goblin(id: nextId(), lane: 3),
            EnemyModel.fastRunner(id: nextId(), lane: 0),
          ]),
        ];
      case 2:
        return [
          WaveConfig(waveNumber: 1, enemies: [
            EnemyModel.fastRunner(id: nextId(), lane: 0),
            EnemyModel.fastRunner(id: nextId(), lane: 2),
            EnemyModel.goblin(id: nextId(), lane: 4),
          ]),
          WaveConfig(waveNumber: 2, enemies: [
            EnemyModel.tank(id: nextId(), lane: 1),
            EnemyModel.goblin(id: nextId(), lane: 3),
          ]),
          WaveConfig(waveNumber: 3, enemies: [
            EnemyModel.tank(id: nextId(), lane: 0),
            EnemyModel.fastRunner(id: nextId(), lane: 2),
            EnemyModel.fastRunner(id: nextId(), lane: 4),
          ]),
        ];
      default:
        return [
          WaveConfig(waveNumber: 1, enemies: [
            EnemyModel.boss(id: nextId(), lane: 2),
            EnemyModel.tank(id: nextId(), lane: 0),
            EnemyModel.tank(id: nextId(), lane: 4),
          ]),
        ];
    }
  }
}
