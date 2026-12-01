extends Node
class_name ArtBuilder

## Procedural sprite generator — creates all SpriteFrames at runtime
## Uses nearest-neighbor pixel art, palette-swappable for Supporter Edition

signal sprites_ready

## Palette definitions: [bg_dark, bg_mid, accent, highlight]
var PALETTES: Dictionary = {
	"green_crt":  [Color8(13,38,20), Color8(38,102,51), Color8(51,230,102), Color8(0,255,76)],
	"amber_crt":  [Color8(38,25,5),  Color8(102,63,13),  Color8(255,153,25), Color8(255,204,51)],
	"cyan_crt":   [Color8(5,25,38),  Color8(13,76,102),  Color8(51,204,255), Color8(102,255,255)],
	"magenta_crt":[Color8(38,5,25),  Color8(102,13,76),  Color8(255,51,178), Color8(255,102,229)],
	"mono_crt":   [Color8(13,13,13), Color8(51,51,51),   Color8(178,178,178), Color8(255,255,255)],
	"true_color": [Color8(25,13,38), Color8(76,38,102),  Color8(204,76,255), Color8(255,153,255)],
}

var _generated: Dictionary = {}
var _active_palette: String = "green_crt"

func _ready() -> void:
	_process_mode = Node.PROCESS_MODE_ALWAYS
	generate_all()

func generate_all() -> void:
	var save = get_node_or_null("/root/SaveManager")
	if save:
		_active_palette = save.get_active_palette()
	
	_generated["player"] = _build_player_sprites()
	_generated["hazard"] = _build_hazard_sprites()
	_generated["collectible"] = _build_collectible_sprites()
	_generated["goal"] = _build_goal_sprites()
	_generated["particles"] = _build_particle_textures()
	
	_assign_to_scenes()
	sprites_ready.emit()

func _get_palette() -> Array[Color]:
	return PALETTES[_active_palette]

func _build_player_sprites() -> SpriteFrames:
	var frames = SpriteFrames.new()
	var p = _get_palette()
	var fw, fh = 16, 16
	
	# Animation data: (name, frames_array, speed, loop)
	# Each frame is a drawing function taking (img, x, y, palette)
	var anims = {
		"idle":        (8, 0.1, true,  _draw_player_idle),
		"run":         (8, 0.05, true, _draw_player_run),
		"jump_start":  (2, 0.05, false, _draw_player_jump_start),
		"jump_peak":   (2, 0.1, true, _draw_player_jump_peak),
		"fall":        (2, 0.1, true, _draw_player_fall),
		"land":        (2, 0.075, false, _draw_player_land),
		"dash":        (3, 0.04, false, _draw_player_dash),
		"wall_slide":  (2, 0.15, true, _draw_player_wall_slide),
		"wall_kick":   (2, 0.05, false, _draw_player_wall_kick),
		"glide":       (4, 0.1, true, _draw_player_glide),
		"death":       (5, 0.1, false, _draw_player_death),
	}
	
	for anim_name in anims:
		var (fc, speed, loop, drawer) = anims[anim_name]
		var anim_frames = []
		
		for i in range(fc):
			var img = Image.create(fw, fh, false, Image.FORMAT_RGBA8)
			img.clear(Color(0, 0, 0, 0))
			drawer(img, i, fc, p)
			var tex = ImageTexture.create_from_image(img)
			anim_frames.append(tex)
		
		frames.add_animation(anim_name)
		for f in anim_frames:
			frames.add_frame(anim_name, f)
		frames.set_animation_speed(anim_name, 1.0 / speed)
		frames.set_animation_loop(anim_name, loop)
	
	return frames

func _build_hazard_sprites() -> SpriteFrames:
	var frames = SpriteFrames.new()
	var p = _get_palette()
	var fw, fh = 16, 16
	
	var anims = {
		"idle": (2, 0.25, true, _draw_spike_idle),
		"hit":  (2, 0.1, false, _draw_spike_hit),
	}
	
	for anim_name in anims:
		var (fc, speed, loop, drawer) = anims[anim_name]
		var anim_frames = []
		
		for i in range(fc):
			var img = Image.create(fw, fh, false, Image.FORMAT_RGBA8)
			img.clear(Color(0, 0, 0, 0))
			drawer(img, i, fc, p)
			var tex = ImageTexture.create_from_image(img)
			anim_frames.append(tex)
		
		frames.add_animation(anim_name)
		for f in anim_frames:
			frames.add_frame(anim_name, f)
		frames.set_animation_speed(anim_name, 1.0 / speed)
		frames.set_animation_loop(anim_name, loop)
	
	return frames

func _build_collectible_sprites() -> SpriteFrames:
	var frames = SpriteFrames.new()
	var p = _get_palette()
	var fw, fh = 16, 16
	
	var anims = {
		"float":   (4, 0.15, true, _draw_vapor_float),
		"collect": (2, 0.125, false, _draw_vapor_collect),
	}
	
	for anim_name in anims:
		var (fc, speed, loop, drawer) = anims[anim_name]
		var anim_frames = []
		
		for i in range(fc):
			var img = Image.create(fw, fh, false, Image.FORMAT_RGBA8)
			img.clear(Color(0, 0, 0, 0))
			drawer(img, i, fc, p)
			var tex = ImageTexture.create_from_image(img)
			anim_frames.append(tex)
		
		frames.add_animation(anim_name)
		for f in anim_frames:
			frames.add_frame(anim_name, f)
		frames.set_animation_speed(anim_name, 1.0 / speed)
		frames.set_animation_loop(anim_name, loop)
	
	return frames

func _build_goal_sprites() -> SpriteFrames:
	var frames = SpriteFrames.new()
	var p = _get_palette()
	var fw, fh = 24, 32
	
	var anims = {
		"idle":     (4, 0.2, true, _draw_goal_idle),
		"activate": (4, 0.125, false, _draw_goal_activate),
	}
	
	for anim_name in anims:
		var (fc, speed, loop, drawer) = anims[anim_name]
		var anim_frames = []
		
		for i in range(fc):
			var img = Image.create(fw, fh, false, Image.FORMAT_RGBA8)
			img.clear(Color(0, 0, 0, 0))
			drawer(img, i, fc, p)
			var tex = ImageTexture.create_from_image(img)
			anim_frames.append(tex)
		
		frames.add_animation(anim_name)
		for f in anim_frames:
			frames.add_frame(anim_name, f)
		frames.set_animation_speed(anim_name, 1.0 / speed)
		frames.set_animation_loop(anim_name, loop)
	
	return frames

func _build_particle_textures() -> Dictionary:
	var tex = {}
	
	# Vapor particle: cross
	var img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.clear(Color(0, 0, 0, 0))
	var p = _get_palette()
	_draw_cross(img, 4, 4, 3, p[2])
	tex["vapor"] = ImageTexture.create_from_image(img)
	
	# Dash particle: horizontal line
	img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.clear(Color(0, 0, 0, 0))
	_draw_line(img, 1, 4, 6, 4, p[3])
	tex["dash"] = ImageTexture.create_from_image(img)
	
	# Hit particle: X
	img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.clear(Color(0, 0, 0, 0))
	_draw_x(img, 4, 4, 3, Color(1, 0.3, 0.2, 1))
	tex["hit"] = ImageTexture.create_from_image(img)
	
	# Goal particle: diamond
	img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.clear(Color(0, 0, 0, 0))
	_draw_diamond(img, 4, 4, 3, p[2])
	tex["goal"] = ImageTexture.create_from_image(img)
	
	return tex

func _assign_to_scenes() -> void:
	# Assign to Player
	var player_scene = load("res://scenes/player/player.tscn")
	if player_scene:
		var player = player_scene.instantiate()
		var anim_sprite = player.get_node("AnimatedSprite2D")
		if anim_sprite:
			anim_sprite.sprite_frames = _generated["player"]
		player.queue_free()
	
	# Assign to Hazard
	var hazard_scene = load("res://scenes/enemies/hazard.tscn")
	if hazard_scene:
		var hazard = hazard_scene.instantiate()
		var anim_sprite = hazard.get_node("AnimatedSprite2D")
		if anim_sprite:
			anim_sprite.sprite_frames = _generated["hazard"]
		hazard.queue_free()
	
	# Assign to Collectible
	var collect_scene = load("res://scenes/pickups/vapor_collectible.tscn")
	if collect_scene:
		var collect = collect_scene.instantiate()
		var anim_sprite = collect.get_node("AnimatedSprite2D")
		if anim_sprite:
			anim_sprite.sprite_frames = _generated["collectible"]
		collect.queue_free()
	
	# Assign to Goal
	var goal_scene = load("res://scenes/entities/stage_goal.tscn")
	if goal_scene:
		var goal = goal_scene.instantiate()
		var anim_sprite = goal.get_node("AnimatedSprite2D")
		if anim_sprite:
			anim_sprite.sprite_frames = _generated["goal"]
		goal.queue_free()
	
	# Update particle textures in scenes
	_update_particle_textures()

func _update_particle_textures() -> void:
	var particles = _generated["particles"]
	
	# Player death vapor
	var player_scene = load("res://scenes/player/player.tscn")
	if player_scene:
		var player = player_scene.instantiate()
		var vapor = player.get_node("DeathVaporBurst")
		if vapor:
			vapor.texture = particles["vapor"]
		player.queue_free()
	
	# Hazard hit particles
	var hazard_scene = load("res://scenes/enemies/hazard.tscn")
	if hazard_scene:
		var hazard = hazard_scene.instantiate()
		var hit_part = hazard.get_node("HitParticles")
		if hit_part:
			hit_part.texture = particles["hit"]
		hazard.queue_free()
	
	# Collectible pickup particles
	var collect_scene = load("res://scenes/pickups/vapor_collectible.tscn")
	if collect_scene:
		var collect = collect_scene.instantiate()
		var pick_part = collect.get_node("PickupParticles")
		if pick_part:
			pick_part.texture = particles["vapor"]
		collect.queue_free()
	
	# Goal particles
	var goal_scene = load("res://scenes/entities/stage_goal.tscn")
	if goal_scene:
		var goal = goal_scene.instantiate()
		var goal_part = goal.get_node("TriggerParticles")
		if goal_part:
			goal_part.texture = particles["goal"]
		goal.queue_free()

# ========== DRAWING FUNCTIONS ==========

func _draw_player_idle(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total - 1)
	var bob = sin(t * PI * 2) * 0.5
	
	# Body
	_fill_rect(img, 4, 6 + int(bob), 8, 8, p[2])
	# Head
	_fill_rect(img, 5, 3 + int(bob), 6, 4, p[3])
	# Eyes
	img.set_pixel(6, 4 + int(bob), p[0])
	img.set_pixel(9, 4 + int(bob), p[0])
	# Feet bob
	if frame % 2 == 0:
		_fill_rect(img, 4, 14 + int(bob), 3, 1, p[2])
		_fill_rect(img, 9, 14 + int(bob), 3, 1, p[2])
	else:
		_fill_rect(img, 5, 14 + int(bob), 2, 1, p[2])
		_fill_rect(img, 9, 14 + int(bob), 2, 1, p[2])

func _draw_player_run(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var phase = frame / float(total) * PI * 2
	var leg_off = sin(phase) * 2.5
	var arm_off = sin(phase + PI) * 1.5
	
	# Body
	_fill_rect(img, 4, 6, 8, 8, p[2])
	# Head
	_fill_rect(img, 5, 3, 6, 4, p[3])
	# Eyes
	img.set_pixel(6, 4, p[0])
	img.set_pixel(9, 4, p[0])
	# Legs
	_fill_rect(img, 4, 14, 3, 2 + int(abs(leg_off)), p[2])
	_fill_rect(img, 9, 14, 3, 2 - int(abs(leg_off)), p[2])
	# Arms
	_fill_rect(img, 2, 7 + int(arm_off), 2, 3, p[2])
	_fill_rect(img, 12, 7 - int(arm_off), 2, 3, p[2])

func _draw_player_jump_start(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var squash = frame == 0
	_fill_rect(img, 4, 7 + (1 if squash else 0), 8, 7 - (1 if squash else 0), p[2])
	_fill_rect(img, 5, 4 + (1 if squash else 0), 6, 3, p[3])
	img.set_pixel(6, 5 + (1 if squash else 0), p[0])
	img.set_pixel(9, 5 + (1 if squash else 0), p[0])
	# Dust puff
	if frame == 0:
		_fill_rect(img, 5, 15, 2, 1, p[1])
		_fill_rect(img, 9, 15, 2, 1, p[1])

func _draw_player_jump_peak(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	_fill_rect(img, 4, 6, 8, 8, p[2])
	_fill_rect(img, 5, 3, 6, 4, p[3])
	img.set_pixel(6, 4, p[0])
	img.set_pixel(9, 4, p[0])
	# Arms up
	_fill_rect(img, 3, 2, 2, 3, p[2])
	_fill_rect(img, 11, 2, 2, 3, p[2])
	# Legs tucked
	_fill_rect(img, 5, 14, 2, 2, p[2])
	_fill_rect(img, 9, 14, 2, 2, p[2])

func _draw_player_fall(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total - 1)
	var tilt = sin(t * PI) * 0.5
	_fill_rect(img, 4, 6, 8, 8, p[2])
	_fill_rect(img, 5, 3, 6, 4, p[3])
	img.set_pixel(6, 4, p[0])
	img.set_pixel(9, 4, p[0])
	# Arms out
	_fill_rect(img, 2, 7, 2, 3, p[2])
	_fill_rect(img, 12, 7, 2, 3, p[2])
	# Legs down
	_fill_rect(img, 5, 14, 2, 2, p[2])
	_fill_rect(img, 9, 14, 2, 2, p[2])

func _draw_player_land(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var squash = frame == 0
	_fill_rect(img, 3, 8 + (1 if squash else 0), 10, 6 - (1 if squash else 0), p[2])
	_fill_rect(img, 4, 5 + (1 if squash else 0), 8, 3, p[3])
	img.set_pixel(6, 6 + (1 if squash else 0), p[0])
	img.set_pixel(9, 6 + (1 if squash else 0), p[0])
	# Impact ring
	if frame == 0:
		_draw_rect(img, 2, 15, 12, 1, p[3])

func _draw_player_dash(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var stretch = frame / float(total - 1)
	var w = int(8 + stretch * 8)
	var x = 4 - int(stretch * 2)
	_fill_rect(img, x, 6, w, 8, p[3])
	_fill_rect(img, x+1, 5, w-2, 2, p[2])
	# Speed lines
	for i in range(3):
		var lx = x - 4 - i * 3
		_draw_line(img, lx, 7, lx + 3, 7, p[1])
		_draw_line(img, x + w + i * 3, 9, x + w + 3 + i * 3, 9, p[1])

func _draw_player_wall_slide(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total - 1)
	var dust = sin(t * PI * 4) > 0
	_fill_rect(img, 4, 5, 8, 10, p[2])
	_fill_rect(img, 5, 2, 6, 4, p[3])
	img.set_pixel(6, 3, p[0])
	img.set_pixel(9, 3, p[0])
	# Wall contact
	_fill_rect(img, 12, 6, 1, 6, p[3])
	if dust:
		_fill_rect(img, 13, 7, 1, 1, p[1])
		_fill_rect(img, 13, 11, 1, 1, p[1])

func _draw_player_wall_kick(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var push = frame == 0
	_fill_rect(img, 3 + (1 if push else 0), 5, 8, 10, p[2])
	_fill_rect(img, 4 + (1 if push else 0), 2, 6, 4, p[3])
	img.set_pixel(5 + (1 if push else 0), 3, p[0])
	img.set_pixel(8 + (1 if push else 0), 3, p[0])
	# Kick effect
	if frame == 0:
		_fill_rect(img, 12, 7, 3, 2, p[3])

func _draw_player_glide(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total - 1)
	var wing = sin(t * PI * 2) * 1.5
	_fill_rect(img, 4, 6, 8, 8, p[2])
	_fill_rect(img, 5, 3, 6, 4, p[3])
	img.set_pixel(6, 4, p[0])
	img.set_pixel(9, 4, p[0])
	# Wings
	_fill_rect(img, 2, 8, int(4 + wing), 2, p[2])
	_fill_rect(img, 10, 8, int(4 - wing), 2, p[2])

func _draw_player_death(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var progress = frame / float(total - 1)
	var parts = int(progress * 8)
	
	# Dissolve from bottom
	for y in range(16):
		for x in range(16):
			if randf() > progress * 0.8:
				var c = _sample_player_pixel(x, y, p)
				if c.a > 0:
					img.set_pixel(x, y, c)
	
	# Vapor burst
	for i in range(5 - frame):
		var px = 8 + randi() % 8 - 4
		var py = 8 + randi() % 8 - 4
		_fill_rect(img, px, py, 1, 1, p[3])

func _sample_player_pixel(x: int, y: int, p: Array[Color]) -> Color:
	# Simplified player silhouette
	if y >= 6 and y < 14 and x >= 4 and x < 12:
		return p[2]
	if y >= 3 and y < 7 and x >= 5 and x < 11:
		return p[3]
	if y == 4 and (x == 6 or x == 9):
		return p[0]
	return Color(0, 0, 0, 0)

func _draw_spike_idle(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total - 1)
	var glow = sin(t * PI * 2) * 0.3 + 0.7
	
	# Spike body
	for y in range(16):
		var w = max(1, int((16 - y) * 0.5))
		var x = 8 - w // 2
		_fill_rect(img, x, y, w, 1, p[2].lerp(p[3], glow * 0.5))
	
	# Tip
	img.set_pixel(8, 0, p[3])
	img.set_pixel(7, 1, p[3])
	img.set_pixel(9, 1, p[3])

func _draw_spike_hit(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var flash = frame == 0
	var c = p[3] if flash else p[2]
	
	for y in range(16):
		var w = max(1, int((16 - y) * 0.5))
		var x = 8 - w // 2
		_fill_rect(img, x, y, w, 1, c)
	
	# Crack
	if flash:
		_draw_line(img, 6, 5, 10, 11, p[0])
		_draw_line(img, 10, 5, 6, 11, p[0])

func _draw_vapor_float(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total) * PI * 2
	var wobble = sin(t) * 1.5
	var r = int(4 + sin(t * 2) * 1.5)
	
	# Outer glow
	for i in range(r + 2):
		var alpha = (1.0 - i / float(r + 2)) * 0.3
		_draw_circle(img, 8, 8 + int(wobble), r - i, p[2].with_a(alpha))
	
	# Core
	_draw_circle(img, 8, 8 + int(wobble), r, p[3])
	
	# Inner highlight
	_draw_circle(img, 7, 7 + int(wobble), max(1, r - 2), p[2])

func _draw_vapor_collect(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var progress = frame / float(total - 1)
	var r = int(4 + progress * 6)
	var alpha = 1.0 - progress
	
	# Expanding ring
	_draw_circle(img, 8, 8, r, p[3].with_a(alpha))
	_draw_circle(img, 8, 8, r - 1, p[2].with_a(alpha * 0.5))
	
	# Particles
	if frame == 0:
		for i in range(8):
			var ang = i * PI / 4
			var px = 8 + cos(ang) * 4
			var py = 8 + sin(ang) * 4
			_fill_rect(img, int(px), int(py), 1, 1, p[3])

func _draw_goal_idle(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var t = frame / float(total) * PI * 2
	var pulse = sin(t) * 0.5 + 0.5
	
	# Base
	_fill_rect(img, 6, 20, 12, 12, p[1])
	# Core
	var c = p[2].lerp(p[3], pulse * 0.5)
	_fill_rect(img, 8, 16, 8, 8, c)
	# Top
	_fill_rect(img, 10, 12, 4, 4, p[3])
	# Glow
	if pulse > 0.7:
		_draw_rect(img, 4, 18, 16, 8, p[3].with_a(0.3))

func _draw_goal_activate(img: Image, frame: int, total: int, p: Array[Color]) -> void:
	var progress = frame / float(total - 1)
	var r = int(8 + progress * 16)
	var alpha = 1.0 - progress
	
	# Expanding rings
	for i in range(3):
		var rr = r + i * 4
		_draw_rect(img, 12 - rr, 16 - rr//2, rr * 2, rr, p[3].with_a(alpha * (1.0 - i * 0.3)))
	
	# Center burst
	_fill_rect(img, 10, 14, 4, 4, p[3])
	_draw_cross(img, 12, 16, 8, p[2])

# ========== HELPER FUNCTIONS ==========

func _fill_rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy in range(h):
		for xx in range(w):
			var px = x + xx
			var py = y + yy
			if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
				img.set_pixel(px, py, color)

func _draw_rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for xx in range(w):
		if x+xx >= 0 and x+xx < img.get_width():
			if y >= 0 and y < img.get_height(): img.set_pixel(x+xx, y, color)
			if y+h-1 >= 0 and y+h-1 < img.get_height(): img.set_pixel(x+xx, y+h-1, color)
	for yy in range(h):
		if y+yy >= 0 and y+yy < img.get_height():
			if x >= 0 and x < img.get_width(): img.set_pixel(x, y+yy, color)
			if x+w-1 >= 0 and x+w-1 < img.get_width(): img.set_pixel(x+w-1, y+yy, color)

func _draw_line(img: Image, x1: int, y1: int, x2: int, y2: int, color: Color) -> void:
	var dx = abs(x2 - x1)
	var dy = abs(y2 - y1)
	var sx = 1 if x1 < x2 else -1
	var sy = 1 if y1 < y2 else -1
	var err = dx - dy
	
	var x = x1
	var y = y1
	while true:
		if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
			img.set_pixel(x, y, color)
		if x == x2 and y == y2:
			break
		var e2 = 2 * err
		if e2 > -dy:
			err -= dy
			x += sx
		if e2 < dx:
			err += dx
			y += sy

func _draw_circle(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x*x + y*y <= r*r:
				var px = cx + x
				var py = cy + y
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, color)

func _draw_cross(img: Image, cx: int, cy: int, size: int, color: Color) -> void:
	_draw_line(img, cx - size, cy, cx + size, cy, color)
	_draw_line(img, cx, cy - size, cx, cy + size, color)

func _draw_x(img: Image, cx: int, cy: int, size: int, color: Color) -> void:
	_draw_line(img, cx - size, cy - size, cx + size, cy + size, color)
	_draw_line(img, cx - size, cy + size, cx + size, cy - size, color)

func _draw_diamond(img: Image, cx: int, cy: int, size: int, color: Color) -> void:
	for y in range(-size, size + 1):
		var w = size - abs(y)
		for x in range(-w, w + 1):
			var px = cx + x
			var py = cy + y
			if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
				img.set_pixel(px, py, color)

func set_palette(palette_name: String) -> void:
	if PALETTES.has(palette_name):
		_active_palette = palette_name
		generate_all()

func get_sprite_frames(category: String) -> SpriteFrames:
	return _generated.get(category, SpriteFrames.new())

func get_particle_texture(name: String) -> Texture2D:
	return _generated["particles"].get(name, Texture2D.new())