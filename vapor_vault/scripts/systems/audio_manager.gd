extends Node

## Audio management with adaptive music layers + procedural SFX

@export_group("Music")
@export var music_tracks: Array[AudioStream] = []
@export var tension_layer: AudioStream

var _music_player: AudioStreamPlayer
var _tension_player: AudioStreamPlayer
var _current_biome: int = 0
var _tension_active: bool = false

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_tension_player = AudioStreamPlayer.new()
	add_child(_music_player)
	add_child(_tension_player)
	
	_music_player.bus = "Music"
	_tension_player.bus = "Music"
	
	_music_player.autoplay = false
	_tension_player.autoplay = false
	
	# Wait for SFXManager to be ready
	var sfx = SFXManager.instance
	if sfx:
		sfx.sfx_ready.connect(_on_sfx_ready)
	else:
		await get_tree().create_timer(0.1).timeout
		sfx = SFXManager.instance

func _on_sfx_ready() -> void:
	pass

func play_music(biome_index: int) -> void:
	if biome_index >= music_tracks.size():
		return
	_current_biome = biome_index
	_music_player.stream = music_tracks[biome_index]
	_music_player.play()
	_tension_player.stream = tension_layer
	_tension_player.play()
	_tension_player.volume_db = -80.0

func set_tension(active: bool) -> void:
	_tension_active = active
	var target_db: float = -6.0 if active else -80.0
	_tween_volume(_tension_player, target_db, 0.5)

func play_sfx(name: String, pitch_var: float = 0.05) -> void:
	var sfx = SFXManager.instance
	if sfx:
		sfx.play(name, pitch_var)

func play_sfx_at(name: String, position: Vector2, pitch_var: float = 0.05) -> void:
	var sfx = SFXManager.instance
	if sfx:
		sfx.play_at_position(name, position, pitch_var)

func play_jump() -> void:
	play_sfx("jump", 0.1)

func play_dash() -> void:
	play_sfx("dash")

func play_land() -> void:
	play_sfx("land")

func play_death() -> void:
	play_sfx("death")
	_music_player.volume_db = -40.0

func play_vapor_pickup() -> void:
	play_sfx("vapor", 0.15)

func play_ability_unlock() -> void:
	play_sfx("ability")

func play_hit() -> void:
	play_sfx("hurt")

func play_wall_kick() -> void:
	play_sfx("jump", 0.05)

func play_ui_click() -> void:
	play_sfx("ui_click")

func play_ui_hover() -> void:
	play_sfx("ui_hover")

func play_win() -> void:
	play_sfx("win")

func _tween_volume(player: AudioStreamPlayer, target_db: float, duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(player, "volume_db", target_db, duration)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

func stop_music() -> void:
	_music_player.stop()
	_tension_player.stop()