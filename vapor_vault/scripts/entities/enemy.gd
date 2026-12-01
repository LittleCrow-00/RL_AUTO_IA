extends CharacterBody2D
class_name Enemy

## Base enemy class - patrol, chase, attack patterns

signal died(position: Vector2)

@export var move_speed: float = 60.0
@export var detection_range: float = 160.0
@export var attack_range: float = 32.0
@export var attack_cooldown: float = 1.5
@export var vapor_reward: int = 5

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_floor: RayCast2D = $RayCastFloor
@onready var ray_wall: RayCast2D = $RayCastWall
@onready var hurtbox: Area2D = $Hurtbox
@onready var detection_area: Area2D = $DetectionArea

var player: Node2D = null
var state: String = "patrol"
var patrol_dir: int = 1
var attack_timer: float = 0.0
var facing_right: bool = true
var dead: bool = false

func _ready() -> void:
	hurtbox.area_entered.connect(_on_hurt)
	detection_area.body_entered.connect(_on_player_detected)
	detection_area.body_exited.connect(_on_player_lost)
	
	var level = get_tree().root.find_child("MainLevel")
	if level:
		player = level.get_node("Entities/Player/Player")

func _physics_process(delta: float) -> void:
	if dead:
		return
	
	attack_timer = max(0.0, attack_timer - delta)
	
	match state:
		"patrol":
			_patrol(delta)
		"chase":
			_chase(delta)
		"attack":
			_attack()
		"stunned":
			velocity.x = lerp(velocity.x, 0.0, 10.0 * delta)

	velocity.y += 980.0 * delta
	move_and_slide()
	
	_update_animation()

func _patrol(delta: float) -> void:
	velocity.x = patrol_dir * move_speed
	
	if not ray_floor.is_colliding() or ray_wall.is_colliding():
		patrol_dir *= -1
		facing_right = patrol_dir > 0

func _chase(delta: float) -> void:
	if not player:
		state = "patrol"
		return
	
	var dir = sign(player.global_position.x - global_position.x)
	velocity.x = dir * move_speed * 1.5
	facing_right = dir > 0
	
	var dist = global_position.distance_to(player.global_position)
	if dist < attack_range and attack_timer <= 0.0:
		state = "attack"
	elif dist > detection_range * 1.5:
		state = "patrol"

func _attack() -> void:
	attack_timer = attack_cooldown
	state = "chase"
	# Attack logic implemented in subclasses

func _on_player_detected(body: Node2D) -> void:
	if body == player:
		state = "chase"

func _on_player_lost(body: Node2D) -> void:
	if body == player:
		state = "patrol"

func _on_hurt(area: Area2D) -> void:
	if dead or area.get_parent().is_in_group("player_dash"):
		return
	
	_die()

func _die() -> void:
	dead = true
	velocity = Vector2.ZERO
	animated_sprite.play("death")
	animated_sprite.animation_finished.connect(queue_free.bind())
	died.emit(global_position)

func _update_animation() -> void:
	animated_sprite.flip_h = not facing_right
	
	if dead:
		return
	
	match state:
		"patrol", "chase":
			animated_sprite.play("run")
		"attack":
			animated_sprite.play("attack")
		"stunned":
			animated_sprite.play("idle")