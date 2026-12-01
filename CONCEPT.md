# VAPOR VAULT — itch.io Concept Pitch

## Core Hook
**"Die. Drink. Descend."**

A 20-minute **Precision Platformer / Micro-Metroidvania** where every death
fuels your next run. You play a **Glitch Wraith** — a digital echo
trapped in a decaying server vault. Your only resource: **VAPOR**,
condensed from the deleted data of your past corpses.

## Why It Sells on itch.io
| Factor | Execution |
|--------|-----------|
| **Distinct Aesthetic** | 1-bit "corrupted CRT" palette (4 colors per biome), scanline
shader, glitch particles. Instantly recognizable in thumbnails. |
| **Clear Value Prop** | "Beat it in 20 min. Master it for months." Speedrun timer
built-in. |
| **Viral Clip Potential** | Hitstop + screen shake + vapor burst on death =
perfect 5-sec TikTok/Reels loop. |
| **Low Scope, High Polish** | 5 biomes × 3 screens each. 1 boss. 3 abilities.
No bloat. |
| **Name-Your-Own-Price Friendly** | Free base game = massive reach. Supporter Pack =
pure cosmetic/QoL, no pay-to-win. |

## Supporter Edition ($2.99) — "CORRUPTED ARCHIVE"
**Zero gameplay advantage. Pure flavor & replayability.**

| Tier | Contents |
|------|----------|
| **Base (Free)** | Full campaign, speedrun mode, 1 palette (Green CRT). |
| **Supporter ($2.99)** | + 5 palette swaps (Amber, Cyan, Magenta, Mono, "True Color")<br>+ **"Glitch Gauntlet"** — 15 handcrafted challenge screens
(no checkpoints, leaderboard)<br>+ **Dev Commentary Nodes** —
in-world terminals with design notes<br>+ **Ghost Replay** — race
your best run<br>+ **Wallpaper Pack** (4K CRT mockups) |

## Game Loop (20 Min First Clear)
1. **Spawn** → Vault Entry (tutorial screen)
2. **Explore** → 5 biomes, non-linear, Metroidvania-lite
   (ability gates: Dash, Wall-Kick, Glide)
3. **Collect Vapor** → From enemy kills & your own death markers
4. **Spend Vapor** → Unlock abilities at **Root Nodes** (save points)
5. **Defeat Core** → Final boss → Escape sequence (auto-scroller)
6. **New Loop** → Speedrun timer starts. Ghost replay unlocked.

## Controls (Mobile + Desktop Unified)
| Action | Keyboard | Gamepad | Touch (Virtual Buttons) |
|--------|----------|---------|-------------------------|
| Move | A/D / ←/→ | Left Stick | Left/Right arrows |
| Jump | Space / W / ↑ | A / South | Jump button (hold = variable height) |
| Dash | Shift / LMB | RB / R1 | Dash button (double-tap move also works) |
| Wall-Kick | Jump near wall | Jump near wall | Jump button near wall |
| Glide | Hold Jump in air | Hold Jump in air | Hold Jump button |
| Pause | Esc / P | Start | Pause icon |

## Technical Scope (Godot 4.3+)
- **Scenes**: Player, Enemy (3 types), Boss, RootNode, VaporPickup,
  AbilityTerminal, BiomeTransition
- **Scripts**: player.gd, enemy.gd, vapor.gd, gamemanager.gd,
  save.gd, ui.gd
- **Shaders**: CRT screen, glitch dissolve, vapor trail
- **Audio**: 8-track adaptive OST (1 layer per biome + tension layer)
- **Input**: `InputMap` actions + virtual button node for Android export

## Marketing Assets (Ready at Launch)
- 60-sec trailer (gameplay only, no text)
- 3 animated GIFs: dash-through-enemy, glitch-death, vapor-spend
- Steam capsule / itch.io banner (616×353)
- Press kit: 10 screenshots, logo variants, one-pager PDF

---

**Next:** Scene tree & folder structure → `player.gd`