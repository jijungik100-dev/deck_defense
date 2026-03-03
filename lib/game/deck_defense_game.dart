import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/enemy_model.dart';
import 'components/sky_scroll_component.dart';
import 'components/grid_component.dart';
import 'components/enemy_component.dart';
import 'utils/perspective_math.dart';

class DeckDefenseGame extends FlameGame {
  final GameState gameState;

  late PerspectiveMath _pm;
  final Map<String, EnemyComponent> _enemyComponents = {};
  EnemyComponent? _selectedEnemy;

  DeckDefenseGame({required this.gameState});

  @override
  Color backgroundColor() => const Color(0xFFFFFFFF);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _pm = PerspectiveMath(
      screenWidth: size.x,
      screenHeight: size.y,
    );

    // ─── 레이어 1: 스크롤 하늘 (최하단) ───
    add(SkyScrollComponent(screenSize: size));

    // ─── 레이어 2: 전장 배경 이미지 (하늘 위에 덮음) ───
    final bgSprite = await loadSprite('battle_background_v2.png');
    add(SpriteComponent(
      sprite: bgSprite,
      size: size,
      position: Vector2.zero(),
    ));

    // ─── 원근 그리드 (7×5, 반투명 라인) ───
    add(PerspectiveGridComponent(
      pm: _pm,
      onTileTap: _onTileTapped,
      showVisuals: true,
    ));

    _spawnEnemies();
    gameState.addListener(_onGameStateChanged);
  }

  void _spawnEnemies() {
    for (final enemy in gameState.enemies) {
      _addEnemyComponent(enemy);
    }
  }

  void _addEnemyComponent(EnemyModel enemy) {
    final comp = EnemyComponent(
      model: enemy,
      pm: _pm,
      onTap: _onEnemyTapped,
    );
    _enemyComponents[enemy.id] = comp;
    add(comp);
  }

  void _onEnemyTapped(EnemyComponent tapped) {
    _selectedEnemy?.setSelected(false);
    if (_selectedEnemy == tapped) {
      _selectedEnemy = null;
    } else {
      tapped.setSelected(true);
      _selectedEnemy = tapped;
    }
  }

  void _onTileTapped(int col, int row) {
    // 타일 탭 처리 (미래: 설치 카드 사용)
  }

  /// 현재 선택된 적 모델 반환 (battle_screen에서 사용)
  EnemyModel? get selectedEnemy => _selectedEnemy?.model;

  void clearSelection() {
    _selectedEnemy?.setSelected(false);
    _selectedEnemy = null;
  }

  void _onGameStateChanged() => _syncEnemies();

  void _syncEnemies() {
    final currentIds = gameState.enemies.map((e) => e.id).toSet();

    // 죽은 적 제거
    final toRemove = _enemyComponents.keys
        .where((id) => !currentIds.contains(id))
        .toList();
    for (final id in toRemove) {
      _enemyComponents[id]?.removeFromParent();
      _enemyComponents.remove(id);
    }

    // 새 적 추가 및 위치 업데이트
    for (final enemy in gameState.enemies) {
      if (_enemyComponents.containsKey(enemy.id)) {
        _enemyComponents[enemy.id]!.updateModel(enemy);
      } else {
        _addEnemyComponent(enemy);
      }
    }
  }

  @override
  void onRemove() {
    gameState.removeListener(_onGameStateChanged);
    super.onRemove();
  }
}
