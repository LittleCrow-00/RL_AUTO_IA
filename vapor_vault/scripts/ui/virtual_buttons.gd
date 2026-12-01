extends CanvasLayer

## Virtual buttons for Android touch controls
## Emits InputMap actions when pressed/released

@onready var left_btn: TextureButton = $LeftBtn
@onready var right_btn: TextureButton = $RightBtn
@onready var jump_btn: TextureButton = $JumpBtn
@onready var dash_btn: TextureButton = $DashBtn
@onready var pause_btn: TextureButton = $PauseBtn

func _ready() -> void:
	left_btn.pressed.connect(_on_left_pressed)
	left_btn.button_up.connect(_on_left_released)
	right_btn.pressed.connect(_on_right_pressed)
	right_btn.button_up.connect(_on_right_released)
	jump_btn.pressed.connect(_on_jump_pressed)
	jump_btn.button_up.connect(_on_jump_released)
	dash_btn.pressed.connect(_on_dash_pressed)
	dash_btn.button_up.connect(_on_dash_released)
	pause_btn.pressed.connect(_on_pause_pressed)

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

func show_buttons() -> void:
	visible = true
	
	var is_android = OS.get_name() == "Android"
	if not is_android:
		visible = false

func hide_buttons() -> void:
	visible = false