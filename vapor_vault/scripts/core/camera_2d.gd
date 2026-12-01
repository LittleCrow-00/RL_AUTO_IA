extends Camera2D
class_name GameCamera

@export var trauma_decay: float = 3.0
@export var max_offset: float = 16.0
@export var max_roll: float = 0.15
@export var shake_freq: float = 25.0
@export var trauma_pow: float = 2.0

var _trauma: float = 0.0
var _shake_offset: Vector2 = Vector2.ZERO
var _shake_roll: float = 0.0
var _juice: Juice = null
var _settings: Settings = null
var _screen_shake_enabled: bool = true

func _ready() -> void:
	_juice = Juice.instance
	if _juice:
		_juice.shake_added.connect(_on_shake_added)
	
	_settings = get_node_or_null("/root/Settings")
	if _settings:
		_screen_shake_enabled = _settings.get_screen_shake()
		_settings.screen_shake_changed.connect(_on_shake_setting)

func _process(delta: float) -> void:
	if not _screen_shake_enabled:
		_trauma = 0.0
		offset = Vector2.ZERO
		rotation = 0.0
		return
	
	_trauma = max(0.0, _trauma - trauma_decay * delta)
	
	var t = pow(_trauma, trauma_pow)
	_shake_offset.x = randf_range(-1.0, 1.0) * max_offset * t
	_shake_offset.y = randf_range(-1.0, 1.0) * max_offset * t
	_shake_roll = randf_range(-1.0, 1.0) * max_roll * t
	
	offset = _shake_offset
	rotation = _shake_roll

func add_trauma(amount: float) -> void:
	if not _screen_shake_enabled:
		return
	_trauma = min(1.0, _trauma + amount)

func _on_shake_added(amount: float) -> void:
	add_trauma(amount)

func _on_shake_setting(enabled: bool) -> void:
	_screen_shake_enabled = enabled
	if not enabled:
		_trauma = 0.0
		offset = Vector2.ZERO
		rotation = 0.0

func set_trauma_decay(decay: float) -> void:
	trauma_decay = decay

func set_max_offset(offset_val: float) -> void:
	max_offset = offset_val

func get_trauma() -> float:
	return _trauma