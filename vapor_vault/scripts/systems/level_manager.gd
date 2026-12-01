extends Node
class_name LevelManager

signal run_started
signal run_ended(time_ms: int, vapor: int, deaths: int)
signal collectible_added(total: int)
signal death_occurred(count: int)
signal checkpoint_reached(position: Vector2)
signal level_complete(stage_id: String, time_ms: int, vapor: int, collectibles: int, deaths: int, is_final: bool)

var run_timer_ms: int = 0
var _timer_active: bool = false
var _start_ticks: int = 0
var _paused_ticks: int = 0
var _total_paused_ms: int = 0

var vapor_this_run: int = 0
var deaths_this_run: int = 0
var collectibles_this_run: int = 0
var checkpoints_activated: Array[Vector2] = []

var _last_checkpoint: Vector2 = Vector2.ZERO
var _current_level_file: String = "res://scenes/levels/main_level.tscn"
var _instant_restart: bool = true

func _ready() -> void:
	_process_mode = Node.PROCESS_MODE_ALWAYS
	
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.game_started.connect(_on_game_started)
		gm.player_died.connect(_on_player_died)
		gm.game_ended.connect(_on_game_ended)
	
	_connect_stage_goals()

func _connect_stage_goals() -> void:
	await get_tree().create_timer(0.1).timeout
	var level = get_tree().root.find_child("MainLevel")
	if level:
		var goals = level.find_children("*", "StageGoal")
		for goal in goals:
			if goal.has_signal("reached"):
				goal.reached.connect(_on_stage_reached)

func _process(delta: float) -> void:
	if _timer_active:
		run_timer_ms = Time.get_ticks_msec() - _start_ticks - _total_paused_ms

func _on_game_started() -> void:
	_start_run()

func _start_run() -> void:
	run_timer_ms = 0
	_start_ticks = Time.get_ticks_msec()
	_total_paused_ms = 0
	_timer_active = true
	vapor_this_run = 0
	deaths_this_run = 0
	collectibles_this_run = 0
	checkpoints_activated = []
	
	var save = get_node_or_null("/root/SaveSystem")
	if save and save.data.has("last_checkpoint"):
		_last_checkpoint = Vector2(
			save.data["last_checkpoint"]["x"],
			save.data["last_checkpoint"]["y"]
		)
	else:
		_last_checkpoint = Vector2(160, 180)
	
	run_started.emit()

func _on_player_died() -> void:
	deaths_this_run += 1
	death_occurred.emit(deaths_this_run)
	
	var save = get_node_or_null("/root/SaveSystem")
	if save:
		save.record_death()
	
	if _instant_restart:
		_respawn_player()
	else:
		_timer_active = false

func _on_game_ended(time_ms: int) -> void:
	_timer_active = false
	run_timer_ms = time_ms
	run_ended.emit(time_ms, vapor_this_run, deaths_this_run)

func _respawn_player() -> void:
	var player = _get_player()
	if not player:
		return
	
	player.global_position = _last_checkpoint
	player.call("revive")
	
	await get_tree().create_timer(0.1).timeout
	_timer_active = true
	_start_ticks = Time.get_ticks_msec() - run_timer_ms - _total_paused_ms

func _get_player() -> Player:
	var level = get_tree().root.find_child("MainLevel")
	if level:
		return level.get_node("Entities/Player/Player", true)
	return null

func add_vapor(amount: int) -> void:
	vapor_this_run += amount
	
	var save = get_node_or_null("/root/SaveSystem")
	if save:
		save.add_vapor(amount)

func add_collectible(amount: int) -> void:
	collectibles_this_run += amount
	collectible_added.emit(collectibles_this_run)

func register_checkpoint(position: Vector2) -> void:
	if position not in checkpoints_activated:
		checkpoints_activated.append(position)
		_last_checkpoint = position
		checkpoint_reached.emit(position)
		
		var save = get_node_or_null("/root/SaveSystem")
		if save:
			save.data["last_checkpoint"] = {"x": position.x, "y": position.y}
			save.save_game()

func get_run_time_ms() -> int:
	return run_timer_ms

func get_vapor() -> int:
	return vapor_this_run

func get_deaths() -> int:
	return deaths_this_run

func get_collectibles() -> int:
	return collectibles_this_run

func pause_timer() -> void:
	if _timer_active:
		_timer_active = false
		_paused_ticks = Time.get_ticks_msec()

func resume_timer() -> void:
	if not _timer_active and _paused_ticks > 0:
		_total_paused_ms += Time.get_ticks_msec() - _paused_ticks
		_paused_ticks = 0
		_timer_active = true
		_start_ticks = Time.get_ticks_msec() - run_timer_ms - _total_paused_ms

func restart_run() -> void:
	get_tree().reload_current_scene()

func quit_to_menu() -> void:
	_timer_active = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func set_instant_restart(enabled: bool) -> void:
	_instant_restart = enabled

func _on_stage_reached(stage_id: String, time_ms: int, vapor: int, collectibles: int) -> void:
	var is_final = stage_id == "core_boss"
	_timer_active = false
	level_complete.emit(stage_id, time_ms, vapor, collectibles, deaths_this_run, is_final)