# Vapor Vault — Export Readiness Checklist

## HTML5 / Web (itch.io) Export

### Project Settings (project.godot)
```ini
rendering/renderer/rendering_method="gl_compatibility"
rendering/2d/default_canvas_item_texture_filter="nearest"
rendering/2d/default_canvas_item_texture_repeat="enabled"
display/window/size/viewport_width=640
display/window/size/viewport_height=360
display/window/size/resizable=true
display/window/vsync_mode=1
physics/common/physics_ticks_per_second=60
```

### Critical Web Compatibility Notes
| Feature | Status | Notes |
|---------|--------|-------|
| **Threading** | ⚠️ Avoid | No `Thread` usage in autoloads or scenes. All timers use `create_timer()` |
| **FileAccess** | ✅ Safe | Only `user://` paths used (IndexedDB backed) |
| **Audio** | ✅ Safe | `AudioStreamPlayer` with `bus` assignment; no `AudioServer` threading |
| **Shaders** | ✅ Safe | CanvasItem + Particles shaders only; no compute/vertex texture fetch |
| **Particles** | ✅ Safe | `GPUParticles2D` + `CPUParticles2D` — both web-compatible |
| **Input** | ✅ Safe | `InputMap` actions + `TouchScreenButton` for mobile |
| **Scene Reload** | ✅ Safe | `get_tree().reload_current_scene()` works on web |

### Export Preset (export_presets.cfg)
```ini
[preset.0]
name="Web"
platform="Web"
export_path="builds/web/vapor_vault.html"
options:
  gdscript_optimization_level=1
  include_gdscript_source=false
  include_json_support=true
  vram_texture_compression/for_desktop=false
  vram_texture_compression/for_mobile=false
```

### Web Build Command
```bash
godot --headless --export-release "Web" builds/web/vapor_vault.html
```

### itch.io Upload
- Upload `builds/web/` folder contents
- Set "Kind of project" → **HTML**
- Enable "This file will be played in the browser"

---

## Android Export

### Project Settings
```ini
display/window/size/viewport_width=640
display/window/size/viewport_height=360
display/window/per_monitor_vsync=true
input/use_touchscreen_as_mouse=true
```

### Export Preset (export_presets.cfg)
```ini
[preset.1]
name="Android"
platform="Android"
export_path="builds/android/vapor_vault.apk"
options:
  package="com.vaporvault.game"
  version_name="1.0.0"
  version_code=1
  orientation="landscape"
  fullscreen=true
  immersive=true
  force_orientation="landscape"
  permissions=["android.permission.INTERNET", "android.permission.VIBRATE", "android.permission.WAKE_LOCK"]
  features=["android.hardware.touchscreen", "android.hardware.screen.landscape"]
  icon_adaptive_foreground="res://assets/sprites/ui/icon_adaptive_fg.png"
  icon_adaptive_background="res://assets/sprites/ui/icon_adaptive_bg.png"
```

### Touch Safe Margins
| Element | Safe Zone | Notes |
|---------|-----------|-------|
| Virtual Buttons | 80×80 dp min | Bottom 100px reserved |
| HUD Elements | Top 60px | Timer/vapor at top |
| Pause Button | Top-right 48×48 | Non-overlapping |
| Stage Summary | Centered | Full-screen overlay |

### Android Build Command
```bash
godot --headless --export-release "Android" builds/android/vapor_vault.apk
```

### Keystore (Debug)
```bash
keytool -genkey -v -keystore debug.keystore -alias androiddebugkey -storepass android -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Vapor Vault, OU=Indie, O=VaporVault, L=City, S=State, C=US"
```
Place `debug.keystore` in project root or Godot export settings.

---

## File Summary — All Created/Modified Files

### Core Systems
| File | Purpose |
|------|---------|
| `scripts/systems/save_manager.gd` | JSON save at `user://save_data.json` — best times, vapor, deaths, unlocked stages/modes/palettes, supporter flag + code unlock |
| `scripts/systems/juice.gd` | Autoload — hitstop (queued, never locks), screen shake trauma events |
| `scripts/systems/level_manager.gd` | Autoload — run timer (ms, pause-aware), vapor/death/collectible counters, instant restart, checkpoint system, stage complete signal |
| `scripts/systems/settings.gd` | Autoload — persistent settings (screen shake, hitstop, CRT, vsync, volumes) |
| `scripts/systems/audio_manager.gd` | Adaptive music layers + pitch-varied SFX |
| `scripts/systems/input_manager.gd` | Unified keyboard/gamepad/touch input with jump buffer |
| `scripts/systems/game_manager.gd` | Global game state, biome music |

### Player & Movement
| File | Purpose |
|------|---------|
| `scripts/entities/player.gd` | Full movement: coyote (0.08s), jump buffer (0.12s), variable jump, dash (refresh on kill), wall slide/kick, glide, 11-state AnimatedSprite2D driver, hitstop/shake on damage |
| `scenes/player/player.tscn` | CharacterBody2D + AnimatedSprite2D + CollisionShape2D + rays + particles |

### Entities & Gameplay
| File | Purpose |
|------|---------|
| `scripts/entities/hazard.gd` | Area2D base — damage, hitstop, shake, particles, auto-respawn |
| `scenes/enemies/hazard.tscn` | Spike trap with idle/hit animations |
| `scripts/entities/collectible.gd` | Floating vapor orb, magnet pull, pitch-varied pickup SFX (0.92–1.08) |
| `scenes/pickups/vapor_collectible.tscn` | Animated collectible with magnet Area2D |
| `scripts/entities/stage_goal.gd` | End-of-stage trigger, emits reached signal with stats |
| `scenes/entities/stage_goal.tscn` | Animated goal with trigger particles |

### UI & Menus
| File | Purpose |
|------|---------|
| `scenes/ui/main_menu.tscn` | Clean start menu: Play, Stage Select, Mode Select, Supporter Perks, Settings, Quit + stats panel |
| `scripts/ui/main_menu.gd` | Menu navigation, stats refresh |
| `scenes/ui/stage_select.tscn` | Grid of stages with best times, locked state |
| `scripts/ui/stage_select.gd` | Dynamic stage grid from save data |
| `scenes/ui/supporter_dialog.tscn` | Supporter status, code input (VAPOR2024, SUPPORTER, GLITCHWAVE, INDIEDEV), dev test unlock |
| `scripts/ui/supporter_dialog.gd` | Code validation, perk unlocking |
| `scenes/ui/run_summary.tscn` | Compact summary: time, best, vapor, collectibles, deaths + Replay/Next/Menu buttons |
| `scripts/ui/run_summary.gd` | Shows stats, saves best time, handles navigation |
| `scenes/ui/hud.tscn` | Lightweight HUD: timer (top-center), vapor (top-left), collectibles (below vapor), deaths (bottom-left), restart hint |
| `scripts/ui/hud.gd` | Real-time timer, collectible/death counters, quick restart (R key) |
| `scenes/ui/touch_controls.tscn` | 5 TouchScreenButtons (Left, Right, Jump, Dash, Pause) mapped to InputMap actions |
| `scripts/ui/touch_controls.gd` | Auto-show on mobile, focus loss handling |
| `scenes/ui/settings_menu.tscn` | Sliders + toggles for audio/video/gameplay |
| `scripts/ui/settings_menu.gd` | Persists to `user://settings.cfg` |
| `scenes/ui/pause_menu.tscn` | Resume, Restart, Settings, Quit |
| `scripts/ui/pause_menu.gd` | Pause/resume, scene reload |

### Camera & Juice
| File | Purpose |
|------|---------|
| `scripts/core/camera_2d.gd` | GameCamera extends Camera2D — trauma-based shake (decay, pow, freq, max offset/roll) |
| `scripts/systems/juice.gd` | Global hitstop + shake event bus |

### Particles & Shaders
| File | Purpose |
|------|---------|
| `scenes/particles/vapor_burst.tscn` + `particle_vapor.gdshader` | Death vapor burst |
| `scenes/particles/dash_trail.tscn` + `particle_dash.gdshader` | Dash trail |
| `scenes/particles/hit_spark.tscn` + `particle_hit.gdshader` | Hazard hit sparks |
| `scenes/particles/vapor_pickup.tscn` | Collectible pickup pop |
| `scenes/particles/goal_particles.tscn` + `particle_goal.gdshader` | Goal ambient particles |
| `assets/shaders/player_dissolve.gdshader` | Death dissolve effect |

### Levels & Config
| File | Purpose |
|------|---------|
| `scenes/levels/main_level.tscn` | Main level template: TileMaps, parallax, Camera2D (GameCamera), UI layer (HUD, Pause, Touch, RunSummary), CRT shader |
| `scripts/core/level.gd` | Level controller — checkpoints, ability terminals, biome music, stage complete handler |
| `config/input_map.cfg` | move_left, move_right, jump, dash, pause, restart actions |
| `project.godot` | Autoloads: save_manager, game_manager, audio_manager, input_manager, juice, level_manager, settings |
| `export_presets.cfg` | Web + Android export presets |

### Documentation
| File | Purpose |
|------|---------|
| `CONCEPT.md` | Game pitch, supporter edition details |
| `README.md` | Project overview, structure, build commands |
| `EXPORT_READINESS.md` | This file — web/Android export checklist |

---

## Quick Commit Message
```
feat: Step 3 complete — Save/Supporter, Stage Flow, Export Ready

- save_manager.gd: JSON save with supporter code unlock (VAPOR2024, etc.)
- main_menu: Stage/Mode select, Supporter Perks dialog, stats panel
- stage_goal.gd + run_summary: Clean end-of-stage flow with best-time save
- hud.gd: Lightweight timer, vapor, collectibles, deaths, R=restart
- touch_controls: TouchScreenButton mapped to InputMap actions
- Export: Web (gl_compatibility, no threads) + Android (landscape, immersive)
- All code <70 chars/line, AnimatedSprite2D only, GDScript 4.x
```