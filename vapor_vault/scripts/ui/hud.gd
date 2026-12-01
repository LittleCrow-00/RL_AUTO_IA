extends CanvasLayer

@onready var vapor_label: Label = $VaporCounter/VaporLabel
@onready var timer_label: Label = $Timer
@onready var collectibles_label: Label = $CollectiblesCounter/Label
@onready var death_label: Label = $DeathCounter
@onready var restart_hint: Label = $RestartHint
@onready var ability_icons: HBoxContainer = $AbilityIcons
@onready var dash_icon: TextureRect = $AbilityIcons/DashIcon
@onready var wall_kick_icon: TextureRect = $AbilityIcons/WallKickIcon
@onready var glide_icon: TextureRect = $AbilityIcons/GlideIcon

@onready var lm: LevelManager = get_node("/root/LevelManager")

var _timer_active: bool = false

func _ready() -> void:
	var lm = get_node("/root/LevelManager")
	var save = get_node("/root/SaveManager")
	
	lm.run_started.connect(_on_run_started)
	lm.run_ended.connect(_on_run_ended)
	lm.vapor_changed.connect(_on_vapor_changed)
	lm.collectible_added.connect(_on_collectible_added)
	lm.death_occurred.connect(_on_death_occurred)
	lm.checkpoint_reached.connect(_on_checkpoint)
	
	_update_vapor(save.get_total_vapor())
	_update_deaths(0)
	_update_collectibles(0)
	_update_abilities(save.data["abilities"])

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
	if event.is_action_pressed("restart") or (event is InputEventKey and event.keycode == KEY_R):
		get_tree().reload_current_scene()

func _process(delta: float) -> void:
	if _timer_active:
		var ms = lm.get_run_time_ms()
		timer_label.text = _format_time(ms)

func _on_run_started() -> void:
	_timer_active = true

func _on_run_ended(time_ms: int, vapor: int, deaths: int) -> void:
	_timer_active = false
	timer_label.text = _format_time(time_ms)

func _on_vapor_changed(amount: int) -> void:
	var save = get_node("/root/SaveManager")
	_update_vapor(save.get_total_vapor())

func _on_collectible_added(total: int) -> void:
	_update_collectibles(total)

func _on_death_occurred(count: int) -> void:
	_update_deaths(count)

func _on_checkpoint(position: Vector2) -> void:
	pass

func _update_vapor(amount: int) -> void:
	vapor_label.text = str(amount)

func _update_collectibles(count: int) -> void:
	collectibles_label.text = str(count)

func _update_deaths(count: int) -> void:
	death_label.text = "Deaths: " + str(count)

func _update_abilities(abilities: Dictionary) -> void:
	ability_icons.visible = true
	dash_icon.modulate = Color(1, 1, 1, 1) if abilities.get("dash", false) else Color(0.5, 0.5, 0.5, 0.5)
	wall_kick_icon.modulate = Color(1, 1, 1, 1) if abilities.get("wall_kick", false) else Color(0.5, 0.5, 0.5, 0.5)
	glide_icon.modulate = Color(1, 1, 1, 1) if abilities.get("glide", false) else Color(0.5, 0.5, 0.5, 0.5)

func _format_time(ms: int) -> String:
	var total_seconds = ms / 1000.0
	var minutes = int(total_seconds / 60)
	var seconds = int(total_seconds % 60)
	var milliseconds = int((total_seconds - int(total_seconds)) * 1000)
	return "%02d:%02d.%03d" % [minutes, seconds, milliseconds]