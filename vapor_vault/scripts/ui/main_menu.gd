extends CanvasLayer

## Main menu - new run, speedrun, gauntlet, palettes, settings

@onready var start_btn: Button = get_node("MenuContainer/StartBtn")
@onready var speedrun_btn: Button = get_node("MenuContainer/SpeedrunBtn")
@onready var gauntlet_btn: Button = get_node("MenuContainer/GauntletBtn")
@onready var palette_btn: Button = get_node("MenuContainer/PaletteBtn")
@onready var settings_btn: Button = get_node("MenuContainer/SettingsBtn")
@onready var quit_btn: Button = get_node("MenuContainer/QuitBtn")
@onready var settings_menu: Node2D = get_node("SettingsMenu")
@onready var palette_menu: Node2D = get_node("PaletteMenu")

var game_manager: GameManager
var save_system: SaveSystem

func _ready() -> void:
	game_manager = get_node("/root/GameManager")
	save_system = get_node("/root/SaveSystem")
	
	start_btn.pressed.connect(_on_start)
	speedrun_btn.pressed.connect(_on_speedrun)
	gauntlet_btn.pressed.connect(_on_gauntlet)
	palette_btn.pressed.connect(_on_palette)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(_on_quit)
	
	_update_gauntlet_visibility()

func _update_gauntlet_visibility() -> void:
	gauntlet_btn.visible = save_system.data["supporter_owned"]

func _on_start() -> void:
	game_manager.start_new_run()
	get_tree().change_scene_to_file("res://scenes/levels/main_level.tscn")

func _on_speedrun() -> void:
	game_manager.start_new_run()
	get_tree().change_scene_to_file("res://scenes/levels/main_level.tscn")

func _on_gauntlet() -> void:
	if not save_system.data["supporter_owned"]:
		return
	game_manager.start_gauntlet("gauntlet_1")
	get_tree().change_scene_to_file("res://scenes/levels/gauntlet_1.tscn")

func _on_palette() -> void:
	palette_menu.visible = true
	palette_menu.call("refresh")

func _on_settings() -> void:
	settings_menu.visible = true

func _on_quit() -> void:
	get_tree().quit()