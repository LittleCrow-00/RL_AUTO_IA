extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var status_label: Label = $Panel/StatusLabel
@onready var code_input: LineEdit = $Panel/CodeContainer/CodeInput
@onready var redeem_btn: Button = $Panel/CodeContainer/RedeemBtn
@onready var test_btn: Button = $Panel/TestUnlockBtn
@onready var close_btn: Button = $Panel/CloseBtn

var save_manager: SaveManager

func _ready() -> void:
	save_manager = get_node("/root/SaveManager")
	overlay.gui_input.connect(_on_overlay_click)
	redeem_btn.pressed.connect(_on_redeem)
	redeem_btn.pressed.connect(_play_click)
	redeem_btn.mouse_entered.connect(_play_hover)
	test_btn.pressed.connect(_on_test_unlock)
	test_btn.pressed.connect(_play_click)
	test_btn.mouse_entered.connect(_play_hover)
	close_btn.pressed.connect(hide)
	close_btn.pressed.connect(_play_click)
	close_btn.mouse_entered.connect(_play_hover)
	code_input.text_submitted.connect(_on_redeem)

func _on_redeem() -> void:
	var code = code_input.text.strip().to_upper()
	if code.is_empty():
		return
	
	if save_manager.try_unlock_supporter(code):
		status_label.text = "Status: UNLOCKED!"
		status_label.theme_override_colors.font_color = Color(0.2, 1.0, 0.5, 1.0)
		code_input.text = ""
		code_input.editable = false
		redeem_btn.disabled = true
		test_btn.disabled = true
	else:
		status_label.text = "Status: Invalid Code"
		status_label.theme_override_colors.font_color = Color(1.0, 0.3, 0.3, 1.0)

func _on_test_unlock() -> void:
	save_manager.data["supporter_unlocked"] = true
	save_manager._unlock_supporter_content()
	save_manager.save()
	_on_redeem_result(true)

func _on_redeem_result(success: bool) -> void:
	if success:
		status_label.text = "Status: UNLOCKED! (Dev Test)"
		status_label.theme_override_colors.font_color = Color(0.2, 1.0, 0.5, 1.0)
		code_input.editable = false
		redeem_btn.disabled = true
		test_btn.disabled = true

func _on_overlay_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		hide()

func show() -> void:
	visible = true
	_refresh_status()

func hide() -> void:
	visible = false

func _refresh_status() -> void:
	if save_manager.is_supporter_unlocked():
		status_label.text = "Status: UNLOCKED"
		status_label.theme_override_colors.font_color = Color(0.2, 1.0, 0.5, 1.0)
		code_input.editable = false
		redeem_btn.disabled = true
		test_btn.disabled = true
	else:
		status_label.text = "Status: Not Unlocked"
		status_label.theme_override_colors.font_color = Color(0.7, 0.7, 0.7, 1.0)
		code_input.editable = true
		redeem_btn.disabled = false
		test_btn.disabled = false
		code_input.text = ""

func _play_click() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_click()

func _play_hover() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_hover()