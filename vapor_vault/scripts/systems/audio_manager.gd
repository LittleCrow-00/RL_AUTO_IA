extends Node

## Audio management with adaptive music layers

@export_group("Music")
@export var music_tracks: Array[AudioStream] = []
@export var tension_layer: AudioStream

@export_group("SFX")
@export var sfx_jump: AudioStream
@export var sfx_dash: AudioStream
@export var sfx_land: AudioStream
@export var sfx_death: AudioStream
@export var sfx_vapor_pickup: AudioStream
@export var sfx_ability_unlock: AudioStream
@export var sfx_hit: AudioStream
@export var sfx_wall_kick: AudioStream

var _music_player: AudioStreamPlayer
var _tension_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _current_biome: int = 0
var _tension_active: bool = false

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_tension_player = AudioStreamPlayer.new()
	_sfx_player = AudioStreamPlayer.new()
	add_child(_music_player)
	add_child(_tension_player)
	add_child(_sfx_player)
	
	_music_player.bus = "Music"
	_tension_player.bus = "Music"
	_sfx_player.bus = "SFX"
	
	_music_player.autoplay = false
	_tension_player.autoplay = false
	_sfx_player.autoplay = false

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

func play_sfx(stream: AudioStream, pitch_var: float = 0.05) -> void:
	_sfx_player.stream = stream
	_sfx_player.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	_sfx_player.play()

func play_jump() -> void:
	play_sfx(sfx_jump, 0.1)

func play_dash() -> void:
	play_sfx(sfx_dash)

func play_land() -> void:
	play_sfx(sfx_land)

func play_death() -> void:
	play_sfx(sfx_death)
	_music_player.volume_db = -40.0

func play_vapor_pickup() -> void:
	play_sfx(sfx_vapor_pickup, 0.15)

func play_sfx_pitch(stream: AudioStream, pitch_min: float, pitch_max: float) -> void:
	_sfx_player.stream = stream
	_sfx_player.pitch_scale = randf_range(pitch_min, pitch_max)
	_sfx_player.play()

func play_ability_unlock() -> void:
	play_sfx(sfx_ability_unlock)

func play_hit() -> void:
	play_sfx(sfx_hit)

func play_wall_kick() -> void:
	play_sfx(sfx_wall_kick)

func _tween_volume(player: AudioStreamPlayer, target_db: float, duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(player, "volume_db", target_db, duration)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

func stop_music() -> void:
	_music_player.stop()
	_tension_player.stop()