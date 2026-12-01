# Vapor Vault — Godot 4 Precision Platformer

**"Die. Drink. Descend."**

A 20-minute Micro-Metroidvania built for itch.io (Web + Android).
Name-your-own-price base game + $2.99 Supporter Edition.

## Features
- Tight precision platforming with coyote time, jump buffer, variable jump height
- 3 abilities: Dash, Wall-Kick, Glide (Metroidvania progression)
- 5 biomes, 1 boss, speedrun timer, ghost replay
- CRT shader aesthetic, hitstop, screen shake, particle juice
- Unified input: Keyboard/Mouse + Gamepad + Touch (Virtual Buttons)
- Supporter Edition: 5 palettes, Glitch Gauntlet (15 challenge screens), dev commentary, ghost replay

## Project Structure
```
vapor_vault/
├── project.godot
├── config/input_map.cfg
├── export_presets.cfg
├── scenes/
│   ├── player/player.tscn
│   ├── levels/main_level.tscn
│   ├── ui/{hud,main_menu,pause_menu,settings_menu,palette_menu,virtual_buttons}.tscn
│   └── particles/{vapor_burst,dash_trail}.tscn
├── scripts/
│   ├── entities/{player.gd,enemy.gd}
│   ├── core/level.gd
│   ├── systems/{game_manager,save_system,audio_manager,input_manager}.gd
│   └── ui/{hud,pause_menu,main_menu,settings_menu,palette_menu,virtual_buttons}.gd
└── assets/
    ├── sprites/{player,enemies,environment,ui,vfx}
    ├── audio/{music,sfx}
    ├── shaders/{particle_vapor,particle_dash,player_dissolve}.gdshader
    └── fonts/pixel_font.tres
```

## Key Scripts

### `player.gd` — Production Movement System
- **Coyote time** (0.08s) + **Jump buffer** (0.12s)
- **Variable jump height** (hold = higher, release early = cut)
- **Snappy acceleration** (ground 25, air 18) + **friction** (ground 28, air 3)
- **Dash** (520px/s, 0.1s, 0.6s cooldown, refresh on kill)
- **Wall slide/kick** + **Glide** (unlockable)
- **State machine** driving `AnimatedSprite2D` (11 states)
- **Juice**: Hitstop (60ms), screen shake, death vapor burst, dash ghosts

### `input_manager.gd` — Unified Input
- Keyboard + Gamepad + Virtual Buttons (Android)
- Jump buffer consumption, dash buffering

### `game_manager.gd` — Global State
- Speedrun timer (ms precision, pause-aware)
- Vapor economy, ability unlocks, biome music layers
- Gauntlet mode support

### `save_system.gd` — Persistent Data
- JSON save at `user://save.json`
- Vapor, abilities, palettes, best time, death count, gauntlet times
- Supporter flag for unlocking cosmetics

## Development
```bash
# Run in Godot 4.3+
godot --path vapor_vault

# Export Web
godot --headless --export-release "Web" builds/web/vapor_vault.html

# Export Android (requires JDK + Android SDK)
godot --headless --export-release "Android" builds/android/vapor_vault.apk
```

## itch.io Launch Checklist
- [ ] Build Web + Android exports
- [ ] Create 60s gameplay trailer
- [ ] 3 animated GIFs (dash, death, vapor spend)
- [ ] 616×353 banner + capsule art
- [ ] Press kit (10 screenshots, logo, one-pager)
- [ ] Set up "Name your own price" + $2.99 Supporter tier
- [ ] Upload Supporter files as "Supporter Edition" download

## Credits
- Engine: Godot 4.3+
- Language: GDScript only
- Art: 1-bit CRT palette (4 colors/biome)
- Audio: 8-track adaptive OST

---

**Built for speed, polished for feel.**