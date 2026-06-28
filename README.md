# Paint Dash

An endless paint-runner built with **Flutter** and the **Flame** engine — with a twist that sets it apart from the usual lane-dodge clones: **you mix your paint to match colour gates.**

You ride a paint drop down a three-lane road, laying a coloured trail. Colour boosts don't *replace* your colour — they **mix into it** (red + blue → purple). Periodic **colour gates** demand a specific shade: nail the match for a big combo, miss it and you get splashed. It turns a reflex runner into a game about *managing colour*.

## The hook: mix to match

- 🎨 **Colour mixing** — every boost blends into the paint you're already carrying, live on your drop and trail.
- 🚪 **Colour gates** — full-width gates sweep in demanding a target colour (shown right on the gate).
- ✅ **Match scoring** — cross a gate carrying a close-enough colour for bonus points + combo; a miss breaks your combo and splashes you.
- 🧭 **MIX TO MATCH HUD** — a `TARGET → YOU` bar always shows what you need vs. what you carry, and boosts are biased toward the pending gate so a match is always reachable.

## Other mechanics

- 🟡 **Coins** to collect and spend.
- 🌈 **Rainbow gates** — briefly turn the drop rainbow and shield you from erasers.
- 🩹 **Water puddles** wash away your recent trail and break your combo.
- ❌ **Erasers** end the run — unless a rainbow gate is shielding you.
- 🖌️ **Trail styles** — Classic, Splatter, Drips, Waves, Neon Glow.
- 🎚️ Speed ramps with distance; combos, high score, coins and settings persist locally.

## Controls

- **Tap** the left / right half of the screen to switch lanes.
- **Swipe** left / right — distance-based, so even a slow drag switches lanes (a long drag steps across multiple).

## Tech stack

| Concern | Choice |
| --- | --- |
| UI / runtime | Flutter (Dart SDK `^3.10.0`) |
| Game engine | [Flame](https://flame-engine.org/) `^1.20.0` |
| State management | [Riverpod](https://riverpod.dev/) `^2.6.1` |
| Persistence | `shared_preferences` |
| Audio | `audioplayers` |

## Project structure

```
lib/
├── app/                 # App shell (MaterialApp)
├── core/constants/      # Game + app constants, asset paths
├── screens/             # Home / menu
├── services/            # Ads, analytics, audio, haptics, remote config, storage
└── games/paint_dash/
    ├── paint_dash_game.dart      # FlameGame: loop, spawning, mixing, gates, scoring
    ├── paint_dash_screen.dart    # GameWidget host + HUD / pause / game-over overlays
    ├── components/               # Player, road, trail, coins, gates, hazards, particles
    ├── models/                   # Lane, PaintColor, TrailStyle, configs
    └── state/                    # Riverpod controller, state, providers
```

## Getting started

```bash
flutter pub get
flutter run

# Quality
flutter analyze
flutter test
```

## License

Copyright © 2026. All rights reserved.
