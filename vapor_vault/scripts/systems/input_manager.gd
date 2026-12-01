extends Node

## Unified input handling for desktop + mobile virtual buttons

signal dash_pressed
signal jump_pressed
signal jump_released
signal pause_pressed

var _move_input: float = 0.0
var _jump_held: bool = false
var _dash_buffer: bool = false
var _jump_buffer_timer: float = 0.0
const JUMP_BUFFER_TIME: float = 0.12

func _ready() -> void:
	set_process(true)
	set_physics_process(true)

func _process(delta: float) -> void:
	_move_input = _get_move_axis()
	
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer -= delta
	
	_handle_keyboard_input()
	_handle_virtual_button_input()

func _physics_process(delta: float) -> void:
	if _dash_buffer:
		dash_pressed.emit()
		_dash_buffer = false

func _get_move_axis() -> float:
	var axis: float = 0.0
	if Input.is_action_pressed("move_left"):
		axis -= 1.0
	if Input.is_action_pressed("move_right"):
		axis += 1.0
	return clamp(axis, -1.0, 1.0)

func _handle_keyboard_input() -> void:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
		_jump_held = true
		jump_pressed.emit()
	
	if Input.is_action_just_released("jump"):
		_jump_held = false
		jump_released.emit()
	
	if Input.is_action_just_pressed("dash"):
		_dash_buffer = true
	
	if Input.is_action_just_pressed("pause"):
		pause_pressed.emit()

func _handle_virtual_button_input() -> void:
	# Virtual buttons emit signals via UI system
	pass

func get_move_axis() -> float:
	return _move_input

func consume_jump_buffer() -> bool:
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = 0.0
		return true
	return false

func is_jump_held() -> bool:
	return _jump_held