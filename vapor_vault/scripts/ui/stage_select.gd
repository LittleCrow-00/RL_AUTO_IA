extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var grid: GridContainer = $Panel/StageGrid
@onready var close_btn: Button = $Panel/CloseBtn

var save_manager: SaveManager
var _stage_buttons: Array[Button] = []

var stage_order: Array[String] = [
	"vault_entry", "core_01", "core_02", "core_03", "core_04", "core_boss"
]

var stage_names: Dictionary = {
	"vault_entry": "Vault Entry",
	"core_01": "Core Sector 1",
	"core_02": "Core Sector 2",
	"core_03": "Core Sector 3",
	"core_04": "Core Sector 4",
	"core_boss": "Core Boss"
}

func _ready() -> void:
	save_manager = get_node("/root/SaveManager")
	overlay.gui_input.connect(_on_overlay_click)
	close_btn.pressed.connect(hide)
	_build_stage_grid()

func _build_stage_grid() -> void:
	for child in grid.get_children():
		child.queue_free()
	_stage_buttons.clear()
	
	for i in range(stage_order.size()):
		var stage_id = stage_order[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(120, 80)
		btn.theme_override_fonts.font = load("res://assets/fonts/pixel_font.tres")
		btn.theme_override_font_sizes.font_size = 16
		
		var unlocked = stage_id in save_manager.get_unlocked_stages()
		var best = save_manager.get_best_time(stage_id)
		
		var text = stage_names[stage_id]
		if best > 0:
			text += "\n%02d:%02d.%03d" % [best/60000, (best%60000)/1000, best%1000]
		if not unlocked:
			text += "\n[LOCKED]"
			btn.disabled = true
			btn.modulate = Color(0.5, 0.5, 0.5, 0.5)
		
		btn.text = text
		btn.pressed.connect(_on_stage_selected.bind(stage_id))
		btn.pressed.connect(_play_click)
		btn.mouse_entered.connect(_play_hover)
		grid.add_child(btn)
		_stage_buttons.append(btn)
	
	close_btn.pressed.connect(_play_click)
	close_btn.mouse_entered.connect(_play_hover)

func _on_stage_selected(stage_id: String) -> void:
	var level_file = "res://scenes/levels/" + stage_id + ".tscn"
	if ResourceLoader.exists(level_file):
		var gm = get_node("/root/GameManager")
		gm.start_new_run()
		hide()
		get_tree().change_scene_to_file(level_file)

func _on_overlay_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		hide()

func show() -> void:
	visible = true
	_build_stage_grid()

func hide() -> void:
	visible = false

func _play_click() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_click()

func _play_hover() -> void:
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_ui_hover()