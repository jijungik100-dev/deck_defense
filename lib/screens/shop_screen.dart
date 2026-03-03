import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card_model.dart';
import '../models/game_state.dart';
import '../widgets/card_widget.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late List<_ShopItem> _shopItems;
  bool _rolled = false;

  @override
  void initState() {
    super.initState();
    _rollShop();
  }

  void _rollShop() {
    final pool = CardModel.defaultCardPool;
    final rand = Random();
    _shopItems = List.generate(4, (i) {
      final card = pool[rand.nextInt(pool.length)];
      return _ShopItem(card: card, price: 20 + rand.nextInt(3) * 10);
    });
    _rolled = true;
  }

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
                const Icon(Icons.storefront, color: Color(0xFF4CAF93)),
                const SizedBox(width: 8),
                const Text(
                  '상점',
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

          // 새로고침 버튼
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Text(
                  '오늘의 상점',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _rollShop()),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('새로고침 (무료)'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4CAF93),
                  ),
                ),
              ],
            ),
          ),

          // 상점 카드 목록
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _shopItems.length,
              itemBuilder: (context, i) {
                final item = _shopItems[i];
                return _ShopCard(
                  item: item,
                  canAfford: state.gold >= item.price,
                  onBuy: () => _buy(context, state, i),
                );
              },
            ),
          ),

          // 안내 문구
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '카드를 구매하면 컬렉션에 추가됩니다.\n덱 구성 탭에서 덱에 편성하세요.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white24, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  void _buy(BuildContext context, GameState state, int index) {
    final item = _shopItems[index];
    if (state.gold < item.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('골드가 부족합니다.'),
          backgroundColor: Color(0xFFE53935),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    state.gold -= item.price;
    // 컬렉션에 중복 추가 (같은 카드 여러 장 보유 허용)
    state.fullCollection.add(item.card);
    setState(() {
      _shopItems.removeAt(index);
    });
    state.notifyListeners();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.card.name} 구매 완료!'),
        backgroundColor: const Color(0xFF4CAF93),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class _ShopItem {
  final CardModel card;
  final int price;
  _ShopItem({required this.card, required this.price});
}

class _ShopCard extends StatelessWidget {
  final _ShopItem item;
  final bool canAfford;
  final VoidCallback onBuy;

  const _ShopCard({
    required this.item,
    required this.canAfford,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F1E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF3A3F5C)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: CardWidget(card: item.card, isPlayable: false),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: canAfford ? onBuy : null,
                icon: const Icon(Icons.monetization_on, size: 14),
                label: Text('${item.price}G'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.white12,
                  disabledForegroundColor: Colors.white24,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
