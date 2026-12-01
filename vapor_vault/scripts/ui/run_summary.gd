extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var stage_name: Label = $Panel/StageName
@onready var time_value: Label = $Panel/StatsContainer/TimeRow/TimeValue
@onready var best_value: Label = $Panel/StatsContainer/BestRow/BestValue
@onready var vapor_value: Label = $Panel/StatsContainer/VaporRow/VaporValue
@onready var collectibles_value: Label = $Panel/StatsContainer/CollectiblesRow/CollectiblesValue
@onready var deaths_value: Label = $Panel/StatsContainer/DeathsRow/DeathsValue

@onready var replay_btn: Button = $Panel/Buttons/ReplayBtn
@onready var next_btn: Button = $Panel/Buttons/NextBtn
@onready var menu_btn: Button = $Panel/Buttons/MenuBtn

var save_manager: SaveManager
var level_manager: LevelManager
var game_manager: GameManager

var _current_stage: String = ""
var _is_final: bool = false
var _next_stage: String = ""

var stage_order: Array[String] = [
	"vault_entry", "core_01", "core_02", "core_03", "core_04", "core_boss"
]

func _ready() -> void:
	save_manager = get_node("/root/SaveManager")
	level_manager = get_node("/root/LevelManager")
	game_manager = get_node("/root/GameManager")
	
	overlay.gui_input.connect(_on_overlay_click)
	replay_btn.pressed.connect(_on_replay)
	replay_btn.pressed.connect(_play_click)
	replay_btn.mouse_entered.connect(_play_hover)
	next_btn.pressed.connect(_on_next)
	next_btn.pressed.connect(_play_click)
	next_btn.mouse_entered.connect(_play_hover)
	menu_btn.pressed.connect(_on_menu)
	menu_btn.pressed.connect(_play_click)
	menu_btn.mouse_entered.connect(_play_hover)

func show_summary(stage_id: String, time_ms: int, vapor: int, collectibles: int, deaths: int, is_final_stage: bool = false) -> void:
	_current_stage = stage_id
	_is_final = is_final_stage
	
	var names = {
		"vault_entry": "Vault Entry",
		"core_01": "Core Sector 1",
		"core_02": "Core Sector 2",
		"core_03": "Core Sector 3",
		"core_04": "Core Sector 4",
		"core_boss": "Core Boss"
	}
	stage_name.text = names.get(stage_id, stage_id)
	
	time_value.text = _format_time(time_ms)
	
	var best = save_manager.get_best_time(stage_id)
	if best > 0:
		best_value.text = _format_time(best)
		if time_ms < best:
			best_value.text += " NEW BEST!"
			best_value.theme_override_colors.font_color = Color(1.0, 0.8, 0.2, 1.0)
	else:
		best_value.text = _format_time(time_ms)
		best_value.text += " FIRST!"
		best_value.theme_override_colors.font_color = Color(0.2, 1.0, 0.6, 1.0)
	
	vapor_value.text = str(vapor)
	collectibles_value.text = str(collectibles)
	deaths_value.text = str(deaths)
	
	var idx = stage_order.find(stage_id)
	if idx >= 0 and idx + 1 < stage_order.size():
		_next_stage = stage_order[idx + 1]
		next_btn.disabled = _next_stage not in save_manager.get_unlocked_stages()
		next_btn.text = "Next Stage"
	else:
		next_btn.disabled = true
		next_btn.text = "Complete"
	
	if _is_final:
		next_btn.disabled = true
		next_btn.text = "Game Complete"
	
	save_manager.record_completion(stage_id, time_ms)
	
	visible = true
	get_tree().paused = true

func _format_time(ms: int) -> String:
	var min = ms / 60000
	var sec = (ms % 60000) / 1000
	var msec = ms % 1000
	return "%02d:%02d.%03d" % [min, sec, msec]

func _on_replay() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_next() -> void:
	if _next_stage.is_empty():
		_on_menu()
		return
	
	get_tree().paused = false
	var level_file = "res://scenes/levels/" + _next_stage + ".tscn"
	if ResourceLoader.exists(level_file):
		game_manager.start_new_run()
		get_tree().change_scene_to_file(level_file)

func _on_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _on_overlay_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		_on_menu()

func _play_click() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_click()

func _play_hover() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_hover()