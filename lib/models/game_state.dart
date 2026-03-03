import 'dart:math';
import 'package:flutter/foundation.dart';
import 'card_model.dart';
import 'enemy_model.dart';

enum BattlePhase { playerTurn, enemyTurn, waveClearing, victory, defeat }

class GameState extends ChangeNotifier {
  // --- 플레이어 기본 정보 ---
  int playerHp = 30;
  int maxPlayerHp = 30;
  int gold = 0;
  int currentStage = 1;

  // --- 덱 ---
  List<CardModel> fullCollection = List.from(CardModel.defaultCardPool);
  List<CardModel> playerDeck = [];
  List<CardModel> drawPile = [];
  List<CardModel> hand = [];
  List<CardModel> discardPile = [];

  // --- 전투 상태 ---
  int maxCost = 5;
  int currentCost = 5;
  int turnCount = 0;
  int damageBonus = 0; // power_up 카드 등 버프
  int damageReduction = 0; // shield_wall 등 방어 버프
  BattlePhase phase = BattlePhase.playerTurn;

  // --- 적 및 웨이브 ---
  List<EnemyModel> enemies = [];
  List<WaveConfig> waves = [];
  int currentWaveIndex = 0;

  final Random _random = Random();

  // --- 전투 진입 ---
  void startBattle(int stage) {
    currentStage = stage;
    playerHp = maxPlayerHp;
    turnCount = 0;
    damageBonus = 0;
    damageReduction = 0;
    phase = BattlePhase.playerTurn;

    // 덱 초기화 (기본 덱 사용)
    if (playerDeck.isEmpty) {
      playerDeck = _buildDefaultDeck();
    }
    drawPile = List.from(playerDeck)..shuffle(_random);
    hand.clear();
    discardPile.clear();

    // 웨이브 로드 및 첫 웨이브 적 소환
    waves = WaveConfig.forStage(stage);
    currentWaveIndex = 0;
    enemies = List.from(waves[0].enemies);

    // 첫 턴 드로우
    _startPlayerTurn();
    notifyListeners();
  }

  List<CardModel> _buildDefaultDeck() {
    final pool = CardModel.defaultCardPool;
    final deck = <CardModel>[];
    // 기본 25장 덱: arrow_shot 8장, quick_shot 5장, heavy_strike 5장, shield_wall 4장, fireball 3장
    for (var i = 0; i < 8; i++) deck.add(pool[0]); // arrow_shot
    for (var i = 0; i < 5; i++) deck.add(pool[5]); // quick_shot
    for (var i = 0; i < 5; i++) deck.add(pool[1]); // heavy_strike
    for (var i = 0; i < 4; i++) deck.add(pool[4]); // shield_wall
    for (var i = 0; i < 3; i++) deck.add(pool[2]); // fireball
    return deck;
  }

  void _startPlayerTurn() {
    currentCost = maxCost;
    damageBonus = 0;
    damageReduction = 0;
    _drawCards(5);
    phase = BattlePhase.playerTurn;
    turnCount++;
  }

  void _drawCards(int count) {
    for (var i = 0; i < count; i++) {
      if (drawPile.isEmpty) {
        if (discardPile.isEmpty) break;
        drawPile = List.from(discardPile)..shuffle(_random);
        discardPile.clear();
      }
      hand.add(drawPile.removeLast());
    }
  }

  // --- 카드 사용 ---
  bool canPlay(CardModel card) =>
      currentCost >= card.cost && phase == BattlePhase.playerTurn;

  void playCard(CardModel card, {EnemyModel? target, int? targetLane}) {
    if (!canPlay(card)) return;
    currentCost -= card.cost;
    hand.remove(card);
    discardPile.add(card);

    final effectValue = card.value + damageBonus;

    switch (card.type) {
      case CardType.attack:
        if (target != null) {
          _dealDamage(target, effectValue);
        }
      case CardType.aoe:
        if (card.targetType == TargetType.allEnemiesInLane && targetLane != null) {
          for (final e in enemies.where((e) => e.lane == targetLane).toList()) {
            _dealDamage(e, effectValue);
          }
        } else {
          for (final e in List.from(enemies)) {
            _dealDamage(e, effectValue);
          }
        }
      case CardType.defense:
        damageReduction += card.value;
      case CardType.buff:
        damageBonus += card.value;
    }

    enemies.removeWhere((e) => e.isDead);
    _checkWaveCleared();
    notifyListeners();
  }

  void _dealDamage(EnemyModel enemy, int damage) {
    final idx = enemies.indexWhere((e) => e.id == enemy.id);
    if (idx < 0) return;
    enemies[idx] = enemies[idx].copyWith(
      currentHp: max(0, enemies[idx].currentHp - damage),
    );
  }

  // --- 턴 종료 (플레이어 → 적 턴) ---
  void endPlayerTurn() {
    if (phase != BattlePhase.playerTurn) return;
    discardPile.addAll(hand);
    hand.clear();
    phase = BattlePhase.enemyTurn;
    notifyListeners();
    _runEnemyTurn();
  }

  void _runEnemyTurn() {
    int totalDamage = 0;

    final updated = <EnemyModel>[];
    for (final enemy in enemies) {
      if (enemy.isFrozen) {
        updated.add(enemy.copyWith(isFrozen: false));
        continue;
      }
      final newCol = enemy.col + enemy.moveSpeed;
      if (newCol >= 7) {
        // 본진 도달
        totalDamage += enemy.attack;
        // 적은 필드에서 제거
      } else {
        updated.add(enemy.copyWith(col: newCol));
      }
    }

    enemies = updated;

    // 피해 적용
    if (totalDamage > 0) {
      final actualDamage = max(0, totalDamage - damageReduction);
      playerHp = max(0, playerHp - actualDamage);
    }

    if (playerHp <= 0) {
      phase = BattlePhase.defeat;
      notifyListeners();
      return;
    }

    _checkWaveCleared();
    if (phase != BattlePhase.victory) {
      _startPlayerTurn();
    }
    notifyListeners();
  }

  void _checkWaveCleared() {
    if (enemies.isNotEmpty) return;

    final nextWave = currentWaveIndex + 1;
    if (nextWave < waves.length) {
      currentWaveIndex = nextWave;
      enemies = List.from(waves[currentWaveIndex].enemies);
      phase = BattlePhase.waveClearing;
    } else {
      // 모든 웨이브 클리어
      gold += 20 + currentStage * 10;
      phase = BattlePhase.victory;
    }
  }

  void nextWave() {
    if (phase != BattlePhase.waveClearing) return;
    _startPlayerTurn();
    notifyListeners();
  }

  // --- 카드 업그레이드 ---
  bool upgradeCard(String cardId) {
    final idx = fullCollection.indexWhere((c) => c.id == cardId);
    if (idx < 0 || gold < 30) return false;
    gold -= 30;
    fullCollection[idx] = fullCollection[idx].copyWith(
      level: fullCollection[idx].level + 1,
      value: (fullCollection[idx].value * 1.5).round(),
    );
    notifyListeners();
    return true;
  }

  // --- 덱 수정 ---
  void setPlayerDeck(List<CardModel> deck) {
    playerDeck = List.from(deck);
    notifyListeners();
  }
}
