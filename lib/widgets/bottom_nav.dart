import 'package:flutter/material.dart';

enum NavTab { deck, home, lab, shop, bestiary }

class BottomNav extends StatelessWidget {
  final NavTab currentTab;
  final void Function(NavTab) onTabSelected;

  const BottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: const Color(0xFF0F0F1E),
      child: Row(
        children: NavTab.values.map((tab) => _buildTab(tab)).toList(),
      ),
    );
  }

  Widget _buildTab(NavTab tab) {
    final isSelected = tab == currentTab;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(tab),
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                isSelected
                    ? 'assets/images/panel_under_selected.png'
                    : 'assets/images/panel_under_default.png',
              ),
              fit: BoxFit.fill,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconFor(tab),
                color: isSelected ? Colors.white : Colors.white54,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                _labelFor(tab),
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white54,
                  fontSize: 10,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(NavTab tab) {
    switch (tab) {
      case NavTab.deck:
        return Icons.style;
      case NavTab.home:
        return Icons.shield;
      case NavTab.lab:
        return Icons.science;
      case NavTab.shop:
        return Icons.storefront;
      case NavTab.bestiary:
        return Icons.menu_book;
    }
  }

  String _labelFor(NavTab tab) {
    switch (tab) {
      case NavTab.deck:
        return '덱 구성';
      case NavTab.home:
        return '전투';
      case NavTab.lab:
        return '연구소';
      case NavTab.shop:
        return '상점';
      case NavTab.bestiary:
        return '도감';
    }
  }
}
