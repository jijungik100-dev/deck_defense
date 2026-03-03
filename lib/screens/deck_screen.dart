import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card_model.dart';
import '../models/game_state.dart';
import '../widgets/card_widget.dart';

class DeckScreen extends StatefulWidget {
  const DeckScreen({super.key});

  @override
  State<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends State<DeckScreen> {
  final Set<String> _selectedIds = {};

  static const int deckSize = 25;

  @override
  void initState() {
    super.initState();
    final deck = context.read<GameState>().playerDeck;
    for (final c in deck) {
      _selectedIds.add(c.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final collection = state.fullCollection;

    return SafeArea(
      child: Column(
        children: [
          // 헤더
          _buildHeader(),

          // 덱 카운터
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '덱: ${_selectedIds.length} / $deckSize장',
                  style: TextStyle(
                    color: _selectedIds.length == deckSize
                        ? const Color(0xFF4CAF93)
                        : Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_selectedIds.length == deckSize)
                  TextButton.icon(
                    onPressed: () => _saveDeck(context, state),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('저장'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF4CAF93),
                    ),
                  ),
              ],
            ),
          ),

          // 카드 목록
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 12,
              ),
              itemCount: collection.length,
              itemBuilder: (context, i) {
                final card = collection[i];
                final isInDeck = _selectedIds.contains(card.id);
                return GestureDetector(
                  onTap: () => _toggleCard(card),
                  child: Stack(
                    children: [
                      CardWidget(
                        card: card,
                        isPlayable: true,
                        isSelected: isInDeck,
                      ),
                      // 레벨 배지
                      if (card.level > 1)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Lv.${card.level}',
                              style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF0F0F1E),
      child: const Row(
        children: [
          Icon(Icons.style, color: Color(0xFF4CAF93)),
          SizedBox(width: 8),
          Text(
            '덱 구성',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 8),
          Text(
            '25장 선택',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _toggleCard(CardModel card) {
    setState(() {
      if (_selectedIds.contains(card.id)) {
        _selectedIds.remove(card.id);
      } else {
        if (_selectedIds.length < deckSize) {
          _selectedIds.add(card.id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('덱은 최대 25장입니다.'),
              duration: Duration(seconds: 1),
              backgroundColor: Color(0xFFE53935),
            ),
          );
        }
      }
    });
  }

  void _saveDeck(BuildContext context, GameState state) {
    final deck = state.fullCollection
        .where((c) => _selectedIds.contains(c.id))
        .toList();
    state.setPlayerDeck(deck);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('덱이 저장되었습니다!'),
        backgroundColor: Color(0xFF4CAF93),
        duration: Duration(seconds: 1),
      ),
    );
  }
}
