import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card_model.dart';
import '../models/game_state.dart';
import '../widgets/card_widget.dart';

class LabScreen extends StatelessWidget {
  const LabScreen({super.key});

  static const int upgradeCost = 30;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();

    return SafeArea(
      child: Column(
        children: [
          // 헤더
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF0F0F1E),
            child: Row(
              children: [
                const Icon(Icons.science, color: Color(0xFF4CAF93)),
                const SizedBox(width: 8),
                const Text(
                  '연구소',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 16),
                const SizedBox(width: 4),
                Text(
                  '${state.gold}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // 업그레이드 안내
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F0F1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.white38, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '골드 $upgradeCost를 소모해 카드를 강화합니다. 강화 시 효과 수치 1.5배 증가.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 카드 목록
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: state.fullCollection.length,
              separatorBuilder: (_, __) => const Divider(
                color: Color(0xFF2A2D3E),
                height: 1,
              ),
              itemBuilder: (context, i) {
                final card = state.fullCollection[i];
                return _UpgradeRow(
                  card: card,
                  canAfford: state.gold >= upgradeCost,
                  onUpgrade: () => _upgrade(context, state, card.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _upgrade(BuildContext context, GameState state, String cardId) {
    final success = state.upgradeCard(cardId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '카드 강화 성공!' : '골드가 부족합니다.'),
        backgroundColor:
            success ? const Color(0xFF4CAF93) : const Color(0xFFE53935),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class _UpgradeRow extends StatelessWidget {
  final CardModel card;
  final bool canAfford;
  final VoidCallback onUpgrade;

  const _UpgradeRow({
    required this.card,
    required this.canAfford,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // 카드 미니 뷰
          SizedBox(
            width: 60,
            height: 84,
            child: CardWidget(card: card, isPlayable: false),
          ),
          const SizedBox(width: 12),
          // 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      card.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFFFD700), width: 0.5),
                      ),
                      child: Text(
                        'Lv.${card.level}',
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  card.description,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 6),
                Text(
                  '효과: ${card.value}  →  다음 강화: ${(card.value * 1.5).round()}',
                  style: const TextStyle(
                    color: Color(0xFF4CAF93),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // 강화 버튼
          ElevatedButton(
            onPressed: canAfford ? onUpgrade : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white12,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_upward, size: 16),
                Text('30G', style: TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
