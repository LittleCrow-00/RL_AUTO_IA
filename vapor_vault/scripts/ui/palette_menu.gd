extends CanvasLayer

## Palette selection menu - supporter palettes locked unless owned

@onready var overlay: ColorRect = get_node("Overlay")
@onready var grid: GridContainer = get_node("Panel/PaletteGrid")
@onready var close_btn: Button = get_node("Panel/CloseBtn")

var save_system: SaveSystem
var game_manager: GameManager

var palettes: Array[Dictionary] = [
	{"id": "green_crt", "name": "Green CRT", "colors": [Color(0.05,0.15,0.08),Color(0.15,0.4,0.2),Color(0.2,0.9,0.4),Color(0.0,1.0,0.3)], "locked": false},
	{"id": "amber_crt", "name": "Amber CRT", "colors": [Color(0.15,0.1,0.02),Color(0.4,0.25,0.05),Color(1.0,0.6,0.1),Color(1.0,0.8,0.2)], "locked": true},
	{"id": "cyan_crt", "name": "Cyan CRT", "colors": [Color(0.02,0.1,0.15),Color(0.05,0.3,0.4),Color(0.2,0.8,1.0),Color(0.4,1.0,1.0)], "locked": true},
	{"id": "magenta_crt", "name": "Magenta CRT", "colors": [Color(0.15,0.02,0.1),Color(0.4,0.05,0.3),Color(1.0,0.2,0.7),Color(1.0,0.4,0.9)], "locked": true},
	{"id": "mono_crt", "name": "Mono CRT", "colors": [Color(0.05,0.05,0.05),Color(0.2,0.2,0.2),Color(0.7,0.7,0.7),Color(1.0,1.0,1.0)], "locked": true},
	{"id": "true_color", "name": "True Color", "colors": [Color(0.1,0.05,0.15),Color(0.3,0.15,0.4),Color(0.8,0.3,1.0),Color(1.0,0.6,1.0)], "locked": true},
]

func _ready() -> void:
	save_system = get_node("/root/SaveSystem")
	game_manager = get_node("/root/GameManager")
	
	overlay.gui_input.connect(_on_overlay_click)
	close_btn.pressed.connect(hide)
	close_btn.pressed.connect(_play_click)
	close_btn.mouse_entered.connect(_play_hover)
	
	for i in range(palettes.size()):
		var btn = grid.get_child(i)
		if btn:
			btn.pressed.connect(_on_palette_selected.bind(i))
			btn.pressed.connect(_play_click)
			btn.mouse_entered.connect(_play_hover)

func refresh() -> void:
	_update_locks()
	_update_selection()

func _update_locks() -> void:
	for i in range(palettes.size()):
		var palette = palettes[i]
		var unlocked = palette["id"] in save_system.data["unlocked_palettes"]
		palette["locked"] = not unlocked
		
		var btn = grid.get_child(i)
		if btn:
			btn.disabled = palette["locked"]
			btn.modulate = Color(1, 1, 1, 1.0) if unlocked else Color(0.5, 0.5, 0.5, 0.5)

func _update_selection() -> void:
	var active = save_system.data["active_palette"]
	for i in range(palettes.size()):
		var btn = grid.get_child(i)
		if btn:
			btn.modulate = Color(0.2, 1.0, 0.5, 1.0) if palettes[i]["id"] == active else btn.modulate

func _on_palette_selected(index: int) -> void:
	var palette = palettes[index]
	if palette["locked"]:
		return
	
	save_system.set_active_palette(palette["id"])
	game_manager.set_palette(palette["id"])
	_update_selection()
	_apply_palette(palette)

func _apply_palette(palette: Dictionary) -> void:
	var crt = get_node("/root/MainLevel/Shaders/CRTEffect")
	if crt and crt.material:
		crt.material.set_shader_parameter("palette_colors", palette["colors"])

func _on_overlay_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		hide()

func show() -> void:
	visible = true
	refresh()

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