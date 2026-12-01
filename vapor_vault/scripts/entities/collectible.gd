extends Area2D
class_name Collectible

signal collected(value: int, position: Vector2)

@export var value: int = 10
@export var float_amplitude: float = 4.0
@export var float_speed: float = 2.5
@export var bob_phase: float = 0.0
@export var pitch_min: float = 0.92
@export var pitch_max: float = 1.08
@export var magnet_range: float = 48.0
@export var magnet_speed: float = 300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var pickup_particles: GpuParticles2D = $PickupParticles
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var magnet_area: Area2D = $MagnetArea

var _start_y: float = 0.0
var _collected: bool = false
var _player: Player = null
var _audio_manager: AudioManager = null
var _level_manager: LevelManager = null

func _ready() -> void:
	_start_y = global_position.y
	body_entered.connect(_on_body_entered)
	magnet_area.body_entered.connect(_on_magnet_entered)
	magnet_area.body_exited.connect(_on_magnet_exited)
	
	_audio_manager = get_node_or_null("/root/AudioManager")
	_level_manager = get_node_or_null("/root/LevelManager")
	
	var level = get_tree().root.find_child("MainLevel")
	if level:
		_player = level.get_node("Entities/Player/Player", true)

func _process(delta: float) -> void:
	if _collected:
		return
	
	_float(delta)
	_magnet_pull(delta)

func _float(delta: float) -> void:
	var t = (Time.get_ticks_msec() / 1000.0) * float_speed + bob_phase
	var y = _start_y + sin(t) * float_amplitude
	global_position = Vector2(global_position.x, y)

func _magnet_pull(delta: float) -> void:
	if not _player or not _player._magnet_active:
		return
	
	var dir = (_player.global_position - global_position).normalized()
	global_position += dir * magnet_speed * delta

func _on_body_entered(body: Node) -> void:
	if _collected or body != _player:
		return
	_collect()

func _on_magnet_entered(body: Node) -> void:
	if body == _player:
		_player._magnet_active = true

func _on_magnet_exited(body: Node) -> void:
	if body == _player:
		_player._magnet_active = false

func _collect() -> void:
	_collected = true
	collision_shape.disabled = true
	
	if animated_sprite:
		animated_sprite.play("collect")
		animated_sprite.animation_finished.connect(queue_free.bind())
	
	if pickup_particles:
		pickup_particles.emitting = true
		pickup_particles.restart()
	
	var pitch = randf_range(pitch_min, pitch_max)
	if _audio_manager:
		_audio_manager.play_sfx_at("vapor", global_position, pitch)
	
	collected.emit(value, global_position)
	
	if _level_manager:
		_level_manager.add_collectible(value)