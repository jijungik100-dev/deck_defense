import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../widgets/bottom_nav.dart';
import 'battle_screen.dart';
import 'deck_screen.dart';
import 'lab_screen.dart';
import 'shop_screen.dart';
import 'bestiary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NavTab _currentTab = NavTab.home;
  bool _isBattleActive = false;
  int _battleStage = 1;

  void _startBattle(int stage) {
    setState(() {
      _isBattleActive = true;
      _battleStage = stage;
      _currentTab = NavTab.home;
    });
  }

  void _exitBattle() {
    setState(() => _isBattleActive = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: _buildBody(),
      bottomNavigationBar: BottomNav(
        currentTab: _currentTab,
        onTabSelected: (tab) {
          setState(() {
            _currentTab = tab;
            if (tab != NavTab.home) {
              _isBattleActive = false;
            }
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isBattleActive && _currentTab == NavTab.home) {
      return BattleScreen(stage: _battleStage, onExit: _exitBattle);
    }
    switch (_currentTab) {
      case NavTab.home:
        return _HomeTab(onStartBattle: _startBattle);
      case NavTab.deck:
        return const DeckScreen();
      case NavTab.lab:
        return const LabScreen();
      case NavTab.shop:
        return const ShopScreen();
      case NavTab.bestiary:
        return const BestiaryScreen();
    }
  }
}

class _HomeTab extends StatelessWidget {
  final void Function(int stage) onStartBattle;

  const _HomeTab({required this.onStartBattle});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();

    return SafeArea(
      child: Column(
        children: [
          // 상단 자원 표시
          _ResourceBar(gold: state.gold, hp: state.playerHp, maxHp: state.maxPlayerHp),
          const SizedBox(height: 24),

          // 타이틀
          const Text(
            'DECK DEFENSE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stage ${state.currentStage}',
            style: const TextStyle(
              color: Color(0xFF4CAF93),
              fontSize: 16,
              letterSpacing: 2,
            ),
          ),

          const Spacer(),

          // 전장 미리보기
          _BattlePreview(stage: state.currentStage),

          const Spacer(),

          // 전투 진입 버튼
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => onStartBattle(state.currentStage),
                    icon: const Icon(Icons.shield, size: 22),
                    label: Text(
                      'Stage ${state.currentStage} 전투 시작',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF93),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.white38, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '적 ${_enemyCountForStage(state.currentStage)}마리 · 웨이브 ${_waveCountForStage(state.currentStage)}',
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  int _enemyCountForStage(int stage) {
    switch (stage) {
      case 1:
        return 6;
      case 2:
        return 8;
      default:
        return 10;
    }
  }

  int _waveCountForStage(int stage) {
    switch (stage) {
      case 1:
        return 2;
      case 2:
        return 3;
      default:
        return 2;
    }
  }
}

class _ResourceBar extends StatelessWidget {
  final int gold;
  final int hp;
  final int maxHp;

  const _ResourceBar({required this.gold, required this.hp, required this.maxHp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFF0F0F1E),
      child: Row(
        children: [
          const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 18),
          const SizedBox(width: 4),
          Text(
            '$gold',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const Icon(Icons.favorite, color: Colors.red, size: 18),
          const SizedBox(width: 4),
          Text(
            '$hp / $maxHp',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _BattlePreview extends StatelessWidget {
  final int stage;

  const _BattlePreview({required this.stage});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 130,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF3A3F5C)),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF0F0F1E),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomPaint(
          painter: _GridPreviewPainter(),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.remove_red_eye, color: Colors.white24, size: 28),
                const SizedBox(height: 6),
                const Text(
                  '전투를 시작하면 전장이 열립니다',
                  style: TextStyle(color: Colors.white24, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GridPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cols = 8;
    const rows = 5;
    final tileW = size.width / cols;
    final tileH = size.height / rows;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(c * tileW, r * tileH, tileW, tileH);
        canvas.drawRect(
          rect,
          Paint()
            ..color = (r + c) % 2 == 0
                ? const Color(0xFF2A2D3E)
                : const Color(0xFF252837),
        );
        canvas.drawRect(
          rect,
          Paint()
            ..color = const Color(0xFF3A3F5C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
