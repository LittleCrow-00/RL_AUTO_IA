extends Area2D
class_name Hazard

signal player_hit

@export var damage: int = 1
@export var hitstop_duration: float = 0.08
@export var shake_amount: float = 0.3
@export var knockback: Vector2 = Vector2(180.0, -280.0)
@export var respawn_delay: float = 0.8
@export var one_shot: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_particles: GpuParticles2D = $HitParticles
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _player: Player = null
var _active: bool = true
var _level_manager: LevelManager = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	_level_manager = get_node_or_null("/root/LevelManager")
	
	var level = get_tree().root.find_child("MainLevel")
	if level:
		_player = level.get_node("Entities/Player/Player", true)

func _on_body_entered(body: Node) -> void:
	if not _active:
		return
	if body == _player and body.has_method("take_damage"):
		_hit_player(body)

func _hit_player(player: Player) -> void:
	if not player.is_vulnerable():
		return
	
	_active = false
	collision_shape.disabled = true
	
	if animated_sprite:
		animated_sprite.play("hit")
	
	if hit_particles:
		hit_particles.emitting = true
		hit_particles.restart()
	
	var juice = Juice.instance
	if juice:
		juice.hitstop(hitstop_duration)
		juice.add_shake(shake_amount)
	
	var cam = get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(shake_amount)
	
	var kb = knockback
	if player.global_position.x < global_position.x:
		kb.x *= -1
	player.take_damage(damage, kb)
	
	# Play hurt sound at hazard position
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("hurt", global_position)
	
	player_hit.emit()
	
	if one_shot:
		await get_tree().create_timer(0.3).timeout
		queue_free()
	else:
		await get_tree().create_timer(respawn_delay).timeout
		_reset()

func _reset() -> void:
	_active = true
	collision_shape.disabled = false
	if animated_sprite:
		animated_sprite.play("idle")

func set_active(active: bool) -> void:
	_active = active
	collision_shape.disabled = not active