extends Area2D
class_name StageGoal

signal reached(stage_id: String, time_ms: int, vapor: int, collectibles: int)

@export var stage_id: String = ""
@export var is_final: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var trigger_particles: GpuParticles2D = $TriggerParticles

var _activated: bool = false
var _level_manager: LevelManager = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_level_manager = get_node_or_null("/root/LevelManager")
	
	if animated_sprite:
		animated_sprite.play("idle")

func _on_body_entered(body: Node) -> void:
	if _activated:
		return
	if not body.is_in_group("player"):
		return
	
	_activated = true
	collision_layer = 0
	collision_mask = 0
	
	if animated_sprite:
		animated_sprite.play("activate")
	
	if trigger_particles:
		trigger_particles.emitting = true
		trigger_particles.restart()
	
	var time_ms = _level_manager.get_run_time_ms() if _level_manager else 0
	var vapor = _level_manager.get_vapor() if _level_manager else 0
	var collectibles = _level_manager.get_collectibles() if _level_manager else 0
	
	# Play win sound
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_win()
	
	reached.emit(stage_id, time_ms, vapor, collectibles)
	
	if _level_manager:
		_level_manager.register_checkpoint(global_position)

func set_stage_id(id: String) -> void:
	stage_id = id