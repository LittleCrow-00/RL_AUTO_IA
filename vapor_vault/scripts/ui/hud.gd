extends CanvasLayer

## HUD - displays vapor, timer, abilities, deaths

@onready var vapor_label: Label = get_node("VaporCounter/VaporLabel")
@onready var timer_label: Label = get_node("Timer")
@onready var ability_icons: HBoxContainer = get_node("AbilityIcons")
@onready var dash_icon: TextureRect = get_node("AbilityIcons/DashIcon")
@onready var wall_kick_icon: TextureRect = get_node("AbilityIcons/WallKickIcon")
@onready var glide_icon: TextureRect = get_node("AbilityIcons/GlideIcon")
@onready var death_label: Label = get_node("DeathCounter")

var _run_start_time: int = 0
var _timer_active: bool = false

func _ready() -> void:
	var gm = get_node("/root/GameManager")
	var save = get_node("/root/SaveSystem")
	
	gm.game_started.connect(_on_game_started)
	gm.game_ended.connect(_on_game_ended)
	gm.vapor_changed.connect(_on_vapor_changed)
	gm.ability_unlocked.connect(_on_ability_unlocked)
	gm.pause_pressed.connect(_on_pause)
	
	_update_vapor(save.data["vapor"])
	_update_deaths(save.data["death_count"])
	_update_abilities(save.data["abilities"])

func _process(delta: float) -> void:
	if _timer_active:
		var ms = Time.get_ticks_msec() - _run_start_time
		timer_label.text = _format_time(ms)

func _on_game_started() -> void:
	_run_start_time = Time.get_ticks_msec()
	_timer_active = true

func _on_game_ended(time_ms: int) -> void:
	_timer_active = false
	timer_label.text = _format_time(time_ms)

func _on_vapor_changed(amount: int) -> void:
	var save = get_node("/root/SaveSystem")
	_update_vapor(save.data["vapor"])

func _update_vapor(amount: int) -> void:
	vapor_label.text = str(amount)

func _update_deaths(count: int) -> void:
	death_label.text = "Deaths: " + str(count)

func _update_abilities(abilities: Dictionary) -> void:
	ability_icons.visible = true
	dash_icon.modulate = Color(1, 1, 1, 1) if abilities["dash"] else Color(0.5, 0.5, 0.5, 0.5)
	wall_kick_icon.modulate = Color(1, 1, 1, 1) if abilities["wall_kick"] else Color(0.5, 0.5, 0.5, 0.5)
	glide_icon.modulate = Color(1, 1, 1, 1) if abilities["glide"] else Color(0.5, 0.5, 0.5, 0.5)

func _on_ability_unlocked(name: String) -> void:
	var save = get_node("/root/SaveSystem")
	_update_abilities(save.data["abilities"])

func _on_pause() -> void:
	_timer_active = not _timer_active

func _format_time(ms: int) -> String:
	var total_seconds = ms / 1000.0
	var minutes = int(total_seconds / 60)
	var seconds = int(total_seconds % 60)
	var milliseconds = int((total_seconds - int(total_seconds)) * 1000)
	return "%02d:%02d.%03d" % [minutes, seconds, milliseconds]