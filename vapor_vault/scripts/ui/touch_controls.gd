extends CanvasLayer

@onready var left_btn: TouchScreenButton = $LeftBtn
@onready var right_btn: TouchScreenButton = $RightBtn
@onready var jump_btn: TouchScreenButton = $JumpBtn
@onready var dash_btn: TouchScreenButton = $DashBtn
@onready var pause_btn: TouchScreenButton = $PauseBtn

func _ready() -> void:
	visible = _is_mobile()
	
	left_btn.pressed.connect(_on_left_pressed)
	left_btn.released.connect(_on_left_released)
	right_btn.pressed.connect(_on_right_pressed)
	right_btn.released.connect(_on_right_released)
	jump_btn.pressed.connect(_on_jump_pressed)
	jump_btn.released.connect(_on_jump_released)
	dash_btn.pressed.connect(_on_dash_pressed)
	dash_btn.released.connect(_on_dash_released)
	pause_btn.pressed.connect(_on_pause_pressed)

func _is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]

func _on_left_pressed() -> void:
	Input.action_press("move_left")

func _on_left_released() -> void:
	Input.action_release("move_left")

func _on_right_pressed() -> void:
	Input.action_press("move_right")

func _on_right_released() -> void:
	Input.action_release("move_right")

func _on_jump_pressed() -> void:
	Input.action_press("jump")

func _on_jump_released() -> void:
	Input.action_release("jump")

func _on_dash_pressed() -> void:
	Input.action_press("dash")

func _on_dash_released() -> void:
	Input.action_release("dash")

func _on_pause_pressed() -> void:
	Input.action_press("pause")
	Input.action_release("pause")

func show_controls() -> void:
	visible = true

func hide_controls() -> void:
	visible = false

func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_WM_FOCUS_IN:
		_release_all()
	elif what == MainLoop.NOTIFICATION_WM_FOCUS_OUT:
		_release_all()

func _release_all() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")
	Input.action_release("dash")