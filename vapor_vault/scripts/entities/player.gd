extends CharacterBody2D
class_name Player

## Movement constants
@export_group("Movement")
@export var move_speed: float = 180.0
@export var accel_ground: float = 25.0
@export var accel_air: float = 18.0
@export var friction_ground: float = 28.0
@export var friction_air: float = 3.0

## Jump constants
@export_group("Jump")
@export var jump_velocity: float = -420.0
@export var jump_cut_velocity: float = -180.0
@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.12
@export var wall_jump_velocity: float = -380.0
@export var wall_jump_push: float = 220.0

## Dash constants
@export_group("Dash")
@export var dash_speed: float = 520.0
@export var dash_duration: float = 0.1
@export var dash_cooldown: float = 0.6
@export var dash_refresh_on_kill: bool = true

## Glide constants
@export_group("Glide")
@export var glide_fall_speed: float = 80.0
@export var glide_accel: float = 8.0

## Wall slide constants
@export_group("Wall Slide")
@export var wall_slide_speed: float = 60.0
@export var wall_kick_velocity_x: float = 280.0
@export var wall_kick_velocity_y: float = -360.0

## Juice constants
@export_group("Juice")
@export var hitstop_duration: float = 0.06
@export var screen_shake_intensity: float = 8.0
@export var screen_shake_duration: float = 0.15

## Component references
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var death_vapor: GpuParticles2D = $DeathVaporBurst
@onready var dash_trail: CPUParticles2D = $DashTrail
@onready var land_particles: CPUParticles2D = $LandParticles
@onready var wall_slide_particles: CPUParticles2D = $WallSlideParticles
@onready var ray_floor: RayCast2D = $RayCastFloor
@onready var ray_wall_l: RayCast2D = $RayCastWallL
@onready var ray_wall_r: RayCast2D = $RayCastWallR
@onready var ray_ceil: RayCast2D = $RayCastCeiling
@onready var hurtbox: Area2D = $Hurtbox

## State machine
enum State {
	IDLE, RUN, JUMP_START, JUMP_PEAK, FALL, LAND,
	DASH, WALL_SLIDE, WALL_KICK, GLIDE, DEATH
}
var current_state: State = State.IDLE
var previous_state: State = State.IDLE

## Timers & buffers
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var hitstop_timer: float = 0.0
var invuln_timer: float = 0.0

## Flags
var is_dashing: bool = false
var can_dash: bool = true
var has_dashed: bool = false
var is_wall_sliding: bool = false
var wall_side: int = 0
var is_gliding: bool = false
var jump_held: bool = false
var was_on_floor: bool = false
var facing_right: bool = true
var dead: bool = false
var _magnet_active: bool = false

## Input references
var input_manager: InputManager
var game_manager: GameManager
var audio_manager: AudioManager
var save_system: SaveSystem

func _ready() -> void:
	input_manager = get_node("/root/InputManager")
	game_manager = get_node("/root/GameManager")
	audio_manager = get_node("/root/AudioManager")
	save_system = get_node("/root/SaveSystem")
	
	input_manager.jump_pressed.connect(_on_jump_pressed)
	input_manager.jump_released.connect(_on_jump_released)
	input_manager.dash_pressed.connect(_on_dash_pressed)
	
	hurtbox.area_entered.connect(_on_hurt)
	
	_update_ability_flags()
	animated_sprite.animation_finished.connect(_on_anim_finished)

func _physics_process(delta: float) -> void:
	if dead:
		return
	
	_tick_timers(delta)
	_handle_hitstop(delta)
	
	if hitstop_timer > 0.0:
		return
	
	_check_ground_state()
	_handle_state_transitions()
	_handle_movement(delta)
	_update_animation()
	_move_and_slide()

func _tick_timers(delta: float) -> void:
	if coyote_timer > 0.0:
		coyote_timer -= delta
	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta
	if dash_timer > 0.0:
		dash_timer -= delta
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta
	if invuln_timer > 0.0:
		invuln_timer -= delta

func _handle_hitstop(delta: float) -> void:
	if hitstop_timer > 0.0:
		hitstop_timer -= delta
		if hitstop_timer <= 0.0:
			Engine.time_scale = 1.0

func _check_ground_state() -> void:
	var on_floor_now = is_on_floor()
	
	if on_floor_now and not was_on_floor:
		_on_land()
	
	if on_floor_now:
		coyote_timer = coyote_time
		has_dashed = false
		can_dash = true
		dash_cooldown_timer = 0.0
	
	was_on_floor = on_floor_now

func _handle_state_transitions() -> void:
	previous_state = current_state
	
	if dead:
		current_state = State.DEATH
		return
	
	if is_dashing:
		current_state = State.DASH
		return
	
	if is_wall_sliding:
		current_state = State.WALL_SLIDE
		return
	
	if is_gliding:
		current_state = State.GLIDE
		return
	
	if is_on_floor():
		if abs(velocity.x) > 10.0:
			current_state = State.RUN
		else:
			current_state = State.IDLE
	else:
		if velocity.y < -50.0:
			current_state = State.JUMP_PEAK
		elif velocity.y > 50.0:
			current_state = State.FALL
		else:
			current_state = State.JUMP_START

func _handle_movement(delta: float) -> void:
	var input_dir = input_manager.get_move_axis()
	
	if is_dashing:
		_apply_dash_physics(delta)
		return
	
	if is_wall_sliding:
		_apply_wall_slide_physics(delta, input_dir)
		return
	
	if is_gliding:
		_apply_glide_physics(delta, input_dir)
		return
	
	if is_on_floor():
		_apply_ground_physics(delta, input_dir)
	else:
		_apply_air_physics(delta, input_dir)
	
	_try_jump()
	_try_wall_kick(input_dir)

func _apply_ground_physics(delta: float, input_dir: float) -> void:
	var target_speed = input_dir * move_speed
	var accel = accel_ground
	var friction = friction_ground
	
	if input_dir == 0.0:
		velocity.x = lerp(velocity.x, 0.0, friction * delta)
	else:
		velocity.x = lerp(velocity.x, target_speed, accel * delta)
	
	if input_dir != 0.0:
		facing_right = input_dir > 0.0

func _apply_air_physics(delta: float, input_dir: float) -> void:
	var target_speed = input_dir * move_speed
	var accel = accel_air
	var friction = friction_air
	
	if input_dir == 0.0:
		velocity.x = lerp(velocity.x, 0.0, friction * delta)
	else:
		velocity.x = lerp(velocity.x, target_speed, accel * delta)
	
	if input_dir != 0.0:
		facing_right = input_dir > 0.0

func _apply_dash_physics(delta: float) -> void:
	velocity.x = dash_speed * (1.0 if facing_right else -1.0)
	velocity.y = 0.0

func _apply_wall_slide_physics(delta: float, input_dir: float) -> void:
	velocity.y = min(velocity.y, wall_slide_speed)
	
	if input_dir == -wall_side:
		velocity.x = lerp(velocity.x, 0.0, 15.0 * delta)
	else:
		velocity.x = lerp(velocity.x, input_dir * move_speed * 0.3, 10.0 * delta)

func _apply_glide_physics(delta: float, input_dir: float) -> void:
	velocity.y = lerp(velocity.y, glide_fall_speed, glide_accel * delta)
	
	if input_dir != 0.0:
		var target = input_dir * move_speed
		velocity.x = lerp(velocity.x, target, accel_air * delta)
		facing_right = input_dir > 0.0

func _try_jump() -> void:
	var jump_pressed = input_manager.consume_jump_buffer()
	var can_coyote = coyote_timer > 0.0
	var on_floor = is_on_floor()
	
	if (jump_pressed or jump_buffer_timer > 0.0) and (on_floor or can_coyote):
		_execute_jump()
		return
	
	if jump_pressed and is_wall_sliding:
		_execute_wall_kick()
		return
	
	if not jump_held and velocity.y < 0.0:
		velocity.y = max(velocity.y, jump_cut_velocity)

func _execute_jump() -> void:
	velocity.y = jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	jump_held = true
	
	is_wall_sliding = false
	wall_slide_particles.emitting = false
	
	audio_manager.play_jump()
	current_state = State.JUMP_START

func _execute_wall_kick() -> void:
	velocity.x = wall_kick_velocity_x * -wall_side
	velocity.y = wall_kick_velocity_y
	
	is_wall_sliding = false
	wall_slide_particles.emitting = false
	
	facing_right = wall_side < 0
	
	audio_manager.play_wall_kick()
	current_state = State.WALL_KICK

func _try_wall_kick(input_dir: float) -> void:
	var save = save_system
	if not save.has_ability("wall_kick"):
		return
	
	var touching_wall = (ray_wall_l.is_colliding() or ray_wall_r.is_colliding())
	
	if touching_wall and not is_on_floor() and velocity.y > 0.0:
		var wall_dir = 1 if ray_wall_r.is_colliding() else -1
		
		if input_dir == wall_dir:
			is_wall_sliding = true
			wall_side = wall_dir
			facing_right = wall_dir < 0
			wall_slide_particles.emitting = true
			animated_sprite.flip_h = not facing_right
		else:
			is_wall_sliding = false
			wall_slide_particles.emitting = false

func _on_jump_pressed() -> void:
	jump_buffer_timer = jump_buffer_time
	jump_held = true

func _on_jump_released() -> void:
	jump_held = false
	
	if is_gliding and save_system.has_ability("glide"):
		is_gliding = false

func _on_dash_pressed() -> void:
	var save = save_system
	if not save.has_ability("dash"):
		return
	if not can_dash or is_dashing:
		return
	if has_dashed and not is_on_floor():
		return
	
	_execute_dash()

func _execute_dash() -> void:
	is_dashing = true
	has_dashed = true
	can_dash = false
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown
	
	dash_trail.emitting = true
	dash_trail.restart()
	
	velocity.y = 0.0
	is_wall_sliding = false
	is_gliding = false
	wall_slide_particles.emitting = false
	
	audio_manager.play_dash()
	_create_dash_ghost()

func _create_dash_ghost() -> void:
	var ghost = animated_sprite.duplicate()
	ghost.modulate = Color(0.3, 0.9, 0.8, 0.6)
	ghost.z_index = 9
	add_child(ghost)
	var tween = create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.15)
	tween.tween_callback(ghost.queue_free.bind())

func _on_land() -> void:
	if previous_state in [State.FALL, State.JUMP_PEAK, State.GLIDE, State.WALL_SLIDE]:
		land_particles.emitting = true
		land_particles.restart()
		audio_manager.play_land()
		current_state = State.LAND
		
		if save_system.has_ability("glide") and jump_held:
			is_gliding = true

func _on_anim_finished() -> void:
	if current_state == State.LAND:
		current_state = State.IDLE
	elif current_state == State.WALL_KICK:
		current_state = State.JUMP_PEAK
	elif current_state == State.DASH and dash_timer <= 0.0:
		is_dashing = false
		dash_trail.emitting = false

func _update_animation() -> void:
	animated_sprite.flip_h = not facing_right
	
	match current_state:
		State.IDLE:
			_play_anim("idle")
		State.RUN:
			_play_anim("run")
		State.JUMP_START:
			_play_anim("jump_start")
		State.JUMP_PEAK:
			_play_anim("jump_peak")
		State.FALL:
			_play_anim("fall")
		State.LAND:
			_play_anim("land")
		State.DASH:
			_play_anim("dash")
		State.WALL_SLIDE:
			_play_anim("wall_slide")
		State.WALL_KICK:
			_play_anim("wall_kick")
		State.GLIDE:
			_play_anim("glide")
		State.DEATH:
			_play_anim("death")

func _play_anim(name: String) -> void:
	if animated_sprite.animation != name:
		animated_sprite.play(name)

func _update_ability_flags() -> void:
	var save = save_system
	# Abilities checked at runtime via save_system.has_ability()

func _on_hurt(area: Area2D) -> void:
	if dead or invuln_timer > 0.0 or is_dashing:
		return
	
	_die()

func _die() -> void:
	dead = true
	velocity = Vector2.ZERO
	
	death_vapor.emitting = true
	death_vapor.restart()
	
	audio_manager.play_death()
	
	_apply_hitstop()
	_shake_screen()
	
	game_manager.on_player_death()
	game_manager.add_vapor(-10)
	
	invuln_timer = 1.5

func revive() -> void:
	dead = false
	invuln_timer = 1.0
	animated_sprite.modulate = Color(1, 1, 1, 1)
	current_state = State.IDLE

func _apply_hitstop() -> void:
	Engine.time_scale = 0.05
	hitstop_timer = hitstop_duration
	var tween = create_tween()
	tween.tween_property(Engine, "time_scale", 1.0, hitstop_duration)

func _shake_screen() -> void:
	var camera = get_viewport().get_camera_2d()
	if camera:
		var tween = create_tween()
		tween.tween_property(camera, "offset", Vector2(
			randf_range(-screen_shake_intensity, screen_shake_intensity),
			randf_range(-screen_shake_intensity, screen_shake_intensity)
		), screen_shake_duration / 4.0).set_loops(4)
		tween.tween_property(camera, "offset", Vector2.ZERO, 0.05)

func collect_vapor(amount: int) -> void:
	game_manager.add_vapor(amount)
	audio_manager.play_vapor_pickup()
	
	if dash_refresh_on_kill and has_dashed:
		has_dashed = false
		can_dash = true

func unlock_ability(name: String) -> void:
	save_system.unlock_ability(name)
	game_manager.unlock_ability(name)
	audio_manager.play_ability_unlock()

func _on_animation_finished() -> void:
	pass

func is_vulnerable() -> bool:
	return not dead and invuln_timer <= 0.0 and not is_dashing

func take_damage(amount: int, knockback: Vector2) -> void:
	if not is_vulnerable():
		return
	
	velocity = knockback
	invuln_timer = 1.0
	
	var juice = Juice.instance
	if juice:
		juice.hitstop(hitstop_duration)
		juice.add_shake(screen_shake_intensity * 0.05)
	
	var cam = get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(screen_shake_intensity * 0.05)
	
	animated_sprite.modulate = Color(1.0, 0.3, 0.3, 1.0)
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color(1, 1, 1, 1), 0.15)
	
	audio_manager.play_hit()