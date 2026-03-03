# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run on connected device or emulator
flutter run

# Run tests
flutter test
flutter test test/widget_test.dart   # single test file

# Static analysis
flutter analyze

# Build
flutter build apk        # Android
flutter build ios        # iOS (requires Xcode)
```

## Architecture

This is a **Flutter + Flame** mobile game. The app is locked to portrait orientation and uses immersive sticky UI mode.

### State Management
`GameState` (`lib/models/game_state.dart`) is a `ChangeNotifier` injected at the root via `ChangeNotifierProvider`. It is the **single source of truth** for all game state: player HP, gold, deck, hand, enemy list, wave progress, and battle phase. All screens read from and write to `GameState` via `context.watch<GameState>()` / `context.read<GameState>()`.

### Flutter ↔ Flame Bridge
`DeckDefenseGame` (`lib/game/deck_defense_game.dart`) is a `FlameGame` rendered inside `GameWidget` within `BattleScreen`. It registers as a listener on `GameState` and syncs `EnemyComponent` instances whenever state changes (`_syncEnemies`). The game does **not** mutate `GameState`; it only reflects it. Enemy selection state (`_selectedEnemy`) lives in `DeckDefenseGame` and is read by `BattleScreen` when a card is played.

### Battle Screen Layout
`BattleScreen` stacks Flutter widgets over the Flame canvas:
- `GameWidget` (full-screen Flame game) as the base layer
- HUD overlay (top: HP, cost, wave info)
- Parchment card tray (positioned using `LayoutBuilder` with pixel-ratio constants relative to a 584×1226 reference size)
- Phase overlays (victory/defeat/wave-clear banners)

### Perspective Grid
`PerspectiveMath` (`lib/game/utils/perspective_math.dart`) computes all grid coordinates for a **7×5 trapezoid perspective projection** calibrated to a 584×1298 reference resolution. It scales proportionally to actual screen size. Grid constants are defined here: `cols = 7`, `rows = 5`. `EnemyModel.col` ranges from 0 (spawn end) to 7; enemies reaching `col >= 7` deal damage to the player and are removed.

### Battle Phase State Machine
```
playerTurn → endPlayerTurn() → enemyTurn → _runEnemyTurn()
  → defeat (playerHp ≤ 0)
  → waveClearing (all enemies dead, more waves remain) → nextWave() → playerTurn
  → victory (all waves cleared)
```
`damageBonus` and `damageReduction` are reset each player turn.

### Data Models
`CardModel` and `EnemyModel` are **immutable** (`Equatable`); mutation is done exclusively via `copyWith`. `CardModel.props = [id, level]` — two cards with the same id but different level are different objects. `EnemyModel.props = [id]`.

### Card Targeting
When playing a card in `BattleScreen._playSelectedCard`:
- `singleEnemy` → passes `target` (selected enemy from Flame, or `enemies.first`)
- `allEnemiesInLane` → passes `targetLane` (lane of selected/first enemy)
- Other types (AoE all, defense, buff) → no target needed

### Assets
Assets live under `assets/images/` and `assets/audio/` (declared in `pubspec.yaml`). The battle scene uses `battle_background_v2.png` as a full-screen sprite over a scrolling sky layer. The card tray uses `deck_under_cover_v2.png`.

### Enemy Rendering
`EnemyComponent` draws pixel-art characters procedurally on `Canvas` using the `_px()` helper (snaps coordinates to pixel grid). Size scales with `PerspectiveMath.tileCenterWidth(row)` so enemies appear larger near the bottom of the perspective grid.
