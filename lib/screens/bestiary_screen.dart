import 'package:flutter/material.dart';
import '../models/enemy_model.dart';

class BestiaryScreen extends StatefulWidget {
  const BestiaryScreen({super.key});

  @override
  State<BestiaryScreen> createState() => _BestiaryScreenState();
}

class _BestiaryScreenState extends State<BestiaryScreen> {
  final List<_EnemyInfo> _entries = [
    _EnemyInfo(
      model: EnemyModel.goblin(id: 'preview', lane: 0),
      lore: '가장 흔히 보이는 적. 평균적인 체력과 이동속도를 가진다.\n'
          '특별한 기믹은 없으나, 숫자로 밀어붙이는 전술을 사용한다.',
      stageAppear: 1,
    ),
    _EnemyInfo(
      model: EnemyModel.fastRunner(id: 'preview', lane: 0),
      lore: '빠른 발로 순식간에 본진에 도달하는 위협적인 적.\n'
          '체력은 낮지만 턴당 2칸씩 이동하므로 우선 처치가 필요하다.',
      stageAppear: 1,
    ),
    _EnemyInfo(
      model: EnemyModel.tank(id: 'preview', lane: 0),
      lore: '두꺼운 철갑으로 무장한 전투병. 매우 높은 체력을 보유한다.\n'
          '단일 고데미지 카드로 집중 공략하거나 광역기를 아껴 처치하라.',
      stageAppear: 2,
    ),
    _EnemyInfo(
      model: EnemyModel.boss(id: 'preview', lane: 0),
      lore: '전장을 통틀어 가장 위협적인 존재.\n'
          '막대한 체력과 강력한 공격력을 동시에 보유한다. '
          '모든 자원을 집중해 최우선 처치해야 한다.',
      stageAppear: 3,
    ),
  ];

  int? _expandedIndex;

  static const Map<EnemyType, Color> _typeColors = {
    EnemyType.normal: Color(0xFF4CAF50),
    EnemyType.fast: Color(0xFFFF9800),
    EnemyType.tank: Color(0xFF9C27B0),
    EnemyType.boss: Color(0xFFE53935),
  };

  static const Map<EnemyType, String> _typeLabels = {
    EnemyType.normal: '일반',
    EnemyType.fast: '고속',
    EnemyType.tank: '탱커',
    EnemyType.boss: '보스',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // 헤더
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF0F0F1E),
            child: const Row(
              children: [
                Icon(Icons.menu_book, color: Color(0xFF4CAF93)),
                SizedBox(width: 8),
                Text(
                  '도감',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '적의 능력치를 파악하고 덱을 준비하세요',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => _buildEntry(i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(int i) {
    final entry = _entries[i];
    final model = entry.model;
    final color = _typeColors[model.type]!;
    final isExpanded = _expandedIndex == i;

    return GestureDetector(
      onTap: () => setState(() {
        _expandedIndex = isExpanded ? null : i;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F1E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isExpanded ? color : const Color(0xFF3A3F5C),
            width: isExpanded ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            // 요약 행
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // 타입 색상 원
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Icon(_iconFor(model.type), color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              model.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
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
                                color: color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _typeLabels[model.type]!,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'HP ${model.maxHp} · ATK ${model.attack} · 이동 ${model.moveSpeed}칸/턴',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 등장 스테이지
                  Column(
                    children: [
                      Text(
                        'Stage',
                        style: const TextStyle(color: Colors.white38, fontSize: 9),
                      ),
                      Text(
                        '${entry.stageAppear}+',
                        style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white38,
                    size: 20,
                  ),
                ],
              ),
            ),

            // 확장 상세 정보
            if (isExpanded) ...[
              const Divider(color: Color(0xFF2A2D3E), height: 1),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 스탯 바
                    _StatBar(label: 'HP', value: model.maxHp, max: 80, color: Colors.red),
                    const SizedBox(height: 6),
                    _StatBar(label: 'ATK', value: model.attack, max: 10, color: Colors.orange),
                    const SizedBox(height: 6),
                    _StatBar(label: 'SPD', value: model.moveSpeed, max: 3, color: Colors.lightBlue),
                    const SizedBox(height: 12),
                    // 설명
                    Text(
                      entry.lore,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconFor(EnemyType type) {
    switch (type) {
      case EnemyType.normal:
        return Icons.person;
      case EnemyType.fast:
        return Icons.directions_run;
      case EnemyType.tank:
        return Icons.security;
      case EnemyType.boss:
        return Icons.whatshot;
    }
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final Color color;

  const _StatBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (value / max).clamp(0.0, 1.0),
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$value',
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _EnemyInfo {
  final EnemyModel model;
  final String lore;
  final int stageAppear;

  _EnemyInfo({required this.model, required this.lore, required this.stageAppear});
}
