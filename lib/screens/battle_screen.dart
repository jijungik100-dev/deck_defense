import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/deck_defense_game.dart';
import '../models/card_model.dart';
import '../models/game_state.dart';
import '../widgets/card_widget.dart';

class BattleScreen extends StatefulWidget {
  final int stage;
  final VoidCallback onExit;

  const BattleScreen({super.key, required this.stage, required this.onExit});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late DeckDefenseGame _game;
  CardModel? _selectedCard;

  @override
  void initState() {
    super.initState();
    final gameState = context.read<GameState>();
    _game = DeckDefenseGame(gameState: gameState);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      gameState.startBattle(widget.stage);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, state, _) {
        return Stack(
          children: [
            // --- Flame 게임 (전장 그리드 + 적) ---
            GameWidget(game: _game),

            // --- 상단 HUD ---
            _buildTopHud(state),

            // --- 하단 카드 패널 (LayoutBuilder로 정확한 위치 계산) ---
            LayoutBuilder(
              builder: (ctx, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                // 기준: 584×1226 게임 위젯 (584×1298 전체화면 - 하단탭 72px)
                final leftMargin  = 4 / 584 * w;
                final parchTop    = 908 / 1226 * h;
                final parchHeight = 242 / 1226 * h;

                return Stack(
                  children: [
                    // 양피지 카드 트레이
                    Positioned(
                      top: parchTop,
                      left: leftMargin,
                      right: leftMargin,
                      height: parchHeight,
                      child: _buildParchment(state),
                    ),
                    // 액션 버튼 (양피지 바로 아래)
                    Positioned(
                      top: parchTop + parchHeight + 4,
                      left: 12,
                      right: 12,
                      child: _buildButtons(state),
                    ),
                  ],
                );
              },
            ),

            // --- 페이즈 오버레이 ---
            if (state.phase == BattlePhase.victory)
              _buildOverlay(
                icon: Icons.emoji_events,
                color: const Color(0xFFFFD700),
                title: '스테이지 클리어!',
                subtitle: '+${20 + state.currentStage * 10} 골드 획득',
                onAction: widget.onExit,
                actionLabel: '로비로 돌아가기',
              ),
            if (state.phase == BattlePhase.defeat)
              _buildOverlay(
                icon: Icons.heart_broken,
                color: const Color(0xFFE53935),
                title: '패배',
                subtitle: '체력이 모두 소진되었습니다.',
                onAction: () {
                  state.startBattle(widget.stage);
                  setState(() => _selectedCard = null);
                },
                actionLabel: '다시 도전',
              ),
            if (state.phase == BattlePhase.waveClearing)
              _buildWaveClearBanner(state),
          ],
        );
      },
    );
  }

  Widget _buildTopHud(GameState state) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: const Color(0xCC0F0F1E),
          child: Row(
            children: [
              // 돌아가기
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white70, size: 18),
                onPressed: widget.onExit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              // 스테이지
              Text(
                'Stage ${state.currentStage}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '웨이브 ${state.currentWaveIndex + 1}/${state.waves.length}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const Spacer(),
              // 체력
              _HpBar(current: state.playerHp, max: state.maxPlayerHp),
              const SizedBox(width: 12),
              // 코스트
              _CostIndicator(current: state.currentCost, max: state.maxCost),
            ],
          ),
        ),
      ),
    );
  }

  /// 양피지 카드 트레이 — Positioned에 의해 크기가 결정됨
  Widget _buildParchment(GameState state) {
    final isPlayerTurn = state.phase == BattlePhase.playerTurn;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/deck_under_cover_v2.png', fit: BoxFit.fill),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: state.hand.isEmpty
              ? Center(
                  child: Text(
                    isPlayerTurn ? '드로우할 카드가 없습니다' : '적 턴 진행 중...',
                    style: const TextStyle(color: Color(0xFF5A3A10), fontSize: 13),
                  ),
                )
              : FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: state.hand.asMap().entries.expand((e) {
                      final card = e.value;
                      final isLast = e.key == state.hand.length - 1;
                      return [
                        CardWidget(
                          card: card,
                          isPlayable: state.canPlay(card),
                          isSelected: _selectedCard?.id == card.id,
                          onTap: () => _onCardTapped(state, card),
                        ),
                        if (!isLast) const SizedBox(width: 8),
                      ];
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }

  /// 액션 버튼 행
  Widget _buildButtons(GameState state) {
    final isPlayerTurn = state.phase == BattlePhase.playerTurn;
    return Row(
      children: [
        if (_selectedCard != null)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _playSelectedCard(state),
              icon: const Icon(Icons.play_arrow, size: 16),
              label: Text('사용 (${_selectedCard!.cost}코스트)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF93),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          )
        else
          Expanded(
            child: Text(
              isPlayerTurn ? '카드를 선택하세요' : '적 이동 처리 중...',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: isPlayerTurn ? () => _endTurn(state) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('턴 종료'),
        ),
      ],
    );
  }

  void _onCardTapped(GameState state, CardModel card) {
    if (!state.canPlay(card)) return;
    setState(() {
      _selectedCard = (_selectedCard?.id == card.id) ? null : card;
    });
  }

  void _playSelectedCard(GameState state) {
    final card = _selectedCard;
    if (card == null) return;

    final target = _game.selectedEnemy ?? (state.enemies.isNotEmpty ? state.enemies.first : null);

    state.playCard(
      card,
      target: card.targetType == TargetType.singleEnemy ? target : null,
      targetLane: card.targetType == TargetType.allEnemiesInLane
          ? (target?.lane ?? 0)
          : null,
    );

    setState(() => _selectedCard = null);
  }

  void _endTurn(GameState state) {
    setState(() => _selectedCard = null);
    state.endPlayerTurn();
  }

  Widget _buildOverlay({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onAction,
    required String actionLabel,
  }) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(actionLabel, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaveClearBanner(GameState state) {
    return Positioned(
      top: 120,
      left: 32,
      right: 32,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xCC4CAF93),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '웨이브 ${state.currentWaveIndex}/${state.waves.length} 클리어!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                onPressed: () => state.nextWave(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF4CAF93),
                ),
                child: const Text('다음 웨이브'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 보조 위젯 ---

class _HpBar extends StatelessWidget {
  final int current;
  final int max;

  const _HpBar({required this.current, required this.max});

  @override
  Widget build(BuildContext context) {
    final ratio = current / max;
    return Row(
      children: [
        const Icon(Icons.favorite, color: Colors.red, size: 16),
        const SizedBox(width: 4),
        SizedBox(
          width: 60,
          height: 8,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: ratio.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: ratio > 0.5
                        ? Colors.green
                        : ratio > 0.25
                            ? Colors.orange
                            : Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$current',
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }
}

class _CostIndicator extends StatelessWidget {
  final int current;
  final int max;

  const _CostIndicator({required this.current, required this.max});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.bolt, color: Color(0xFFFFD700), size: 16),
        const SizedBox(width: 2),
        Text(
          '$current/$max',
          style: const TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
