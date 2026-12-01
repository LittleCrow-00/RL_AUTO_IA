extends Node

## Global game state, scene transitions, speedrun timer

signal game_started
signal game_ended(time_ms: int)
signal player_died
signal vapor_changed(amount: int)
signal ability_unlocked(name: String)
signal palette_changed(name: String)

enum GameState { MENU, PLAYING, PAUSED, DEATH, VICTORY, GAUNTLET }

var current_state: GameState = GameState.MENU
var run_start_time: int = 0
var run_paused_time: int = 0
var total_paused_time: int = 0
var current_level: String = "vault_entry"
var vapor_this_run: int = 0

@onready var save_system: SaveSystem = get_node("/root/SaveSystem")

func _ready() -> void:
	_save_system = save_system

func start_new_run() -> void:
	current_state = GameState.PLAYING
	run_start_time = Time.get_ticks_msec()
	total_paused_time = 0
	vapor_this_run = 0
	game_started.emit()

func pause_game() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		run_paused_time = Time.get_ticks_msec()
		get_tree().paused = true

func resume_game() -> void:
	if current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		total_paused_time += Time.get_ticks_msec() - run_paused_time
		get_tree().paused = false

func on_player_death() -> void:
	current_state = GameState.DEATH
	player_died.emit()
	save_system.record_death()

func on_player_victory() -> void:
	current_state = GameState.VICTORY
	var final_time = get_run_time_ms()
	save_system.record_completion(final_time)
	game_ended.emit(final_time)

func add_vapor(amount: int) -> void:
	vapor_this_run += amount
	save_system.add_vapor(amount)
	vapor_changed.emit(amount)

func unlock_ability(name: String) -> void:
	save_system.unlock_ability(name)
	ability_unlocked.emit(name)

func get_run_time_ms() -> int:
	if current_state == GameState.PLAYING:
		return Time.get_ticks_msec() - run_start_time - total_paused_time
	return Time.get_ticks_msec() - run_start_time - total_paused_time

func get_vapor() -> int:
	return save_system.data["vapor"]

func has_ability(name: String) -> bool:
	return save_system.has_ability(name)

func set_palette(name: String) -> void:
	save_system.set_active_palette(name)
	palette_changed.emit(name)

func start_gauntlet(level: String) -> void:
	current_state = GameState.GAUNTLET
	current_level = level
	run_start_time = Time.get_ticks_msec()
	total_paused_time = 0
	game_started.emit()

func end_gauntlet(level: String) -> void:
	var final_time = get_run_time_ms()
	save_system.record_gauntlet_time(level, final_time)
	current_state = GameState.MENU