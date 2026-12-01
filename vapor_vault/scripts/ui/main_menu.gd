extends CanvasLayer

@onready var play_btn: Button = $MenuContainer/PlayBtn
@onready var stage_select_btn: Button = $MenuContainer/StageSelectBtn
@onready var mode_select_btn: Button = $MenuContainer/ModeSelectBtn
@onready var supporter_btn: Button = $MenuContainer/SupporterBtn
@onready var settings_btn: Button = $MenuContainer/SettingsBtn
@onready var quit_btn: Button = $MenuContainer/QuitBtn

@onready var best_time_label: Label = $StatsPanel/VBoxContainer/BestTimeLabel
@onready var total_vapor_label: Label = $StatsPanel/VBoxContainer/TotalVaporLabel
@onready var runs_label: Label = $StatsPanel/VBoxContainer/RunsLabel

@onready var stage_select: Node2D = $StageSelect
@onready var supporter_dialog: Node2D = $SupporterDialog
@onready var settings_menu: Node2D = $SettingsMenu

var save_manager: SaveManager
var game_manager: GameManager

func _ready() -> void:
	save_manager = get_node("/root/SaveManager")
	game_manager = get_node("/root/GameManager")
	
	var buttons = [play_btn, stage_select_btn, mode_select_btn, supporter_btn, settings_btn, quit_btn]
	for btn in buttons:
		btn.pressed.connect(_play_click)
		btn.mouse_entered.connect(_play_hover)
	
	play_btn.pressed.connect(_on_play)
	stage_select_btn.pressed.connect(_on_stage_select)
	mode_select_btn.pressed.connect(_on_mode_select)
	supporter_btn.pressed.connect(_on_supporter)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(_on_quit)
	
	save_manager.save_updated.connect(_refresh_stats)
	_refresh_stats()

func _refresh_stats() -> void:
	var best = save_manager.get_best_time("vault_entry")
	if best > 0:
		best_time_label.text = "Best: %02d:%02d.%03d" % [best/60000, (best%60000)/1000, best%1000]
	else:
		best_time_label.text = "Best: --:--.---"
	
	total_vapor_label.text = "Total Vapor: %d" % save_manager.get_total_vapor()
	runs_label.text = "Runs: %d" % save_manager.get_stats()["runs_completed"]

func _on_play() -> void:
	game_manager.start_new_run()
	get_tree().change_scene_to_file("res://scenes/levels/vault_entry.tscn")

func _on_stage_select() -> void:
	stage_select.call("show")

func _on_mode_select() -> void:
	var modes = save_manager.get_unlocked_modes()
	if modes.size() <= 1:
		return
	# TODO: Open mode select dialog
	_on_play()

func _on_supporter() -> void:
	supporter_dialog.call("show")

func _on_settings() -> void:
	settings_menu.call("show")

func _on_quit() -> void:
	get_tree().quit()

func _play_click() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_click()

func _play_hover() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_hover()