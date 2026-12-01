extends CanvasLayer

## Pause menu - resume, restart, settings, quit

@onready var resume_btn: Button = get_node("Panel/ResumeBtn")
@onready var restart_btn: Button = get_node("Panel/RestartBtn")
@onready var settings_btn: Button = get_node("Panel/SettingsBtn")
@onready var quit_btn: Button = get_node("Panel/QuitBtn")

func _ready() -> void:
	var buttons = [resume_btn, restart_btn, settings_btn, quit_btn]
	for btn in buttons:
		btn.pressed.connect(_play_click)
		btn.mouse_entered.connect(_play_hover)
	
	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(_on_quit)
	
	var gm = get_node("/root/GameManager")
	gm.pause_pressed.connect(toggle_pause)

func toggle_pause() -> void:
	visible = not visible
	if visible:
		get_tree().paused = true
		resume_btn.grab_focus()
	else:
		get_tree().paused = false

func _on_resume() -> void:
	toggle_pause()

func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_settings() -> void:
	# TODO: Open settings submenu
	pass

func _on_quit() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and visible:
		toggle_pause()

func _play_click() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_click()

func _play_hover() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_hover()