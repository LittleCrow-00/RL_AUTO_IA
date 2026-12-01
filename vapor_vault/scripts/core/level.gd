extends Node2D

## Main level controller - handles biome state, checkpoints, transitions

signal biome_changed(biome_index: int)
signal checkpoint_activated(position: Vector2)
signal ability_terminal_interacted(ability_name: String)

@export var biome_index: int = 0
@export var checkpoints: Array[Node2D] = []
@export var ability_terminals: Array[Node2D] = []

var _active_checkpoint: Node2D = null
var _player: Node2D = null

func _ready() -> void:
	_player = get_node("Entities/Player/Player")
	_setup_checkpoints()
	_setup_terminals()
	_connect_signals()

func _setup_checkpoints() -> void:
	for cp in checkpoints:
		if cp.has_method("activated"):
			cp.activated.connect(_on_checkpoint_activated.bind(cp))
		elif cp.has_signal("activated"):
			cp.connect("activated", _on_checkpoint_activated.bind(cp))

func _setup_terminals() -> void:
	for term in ability_terminals:
		if term.has_signal("interacted"):
			term.connect("interacted", _on_terminal_interacted)

func _connect_signals() -> void:
	var gm = get_node("/root/GameManager")
	gm.game_started.connect(_on_game_started)
	gm.player_died.connect(_on_player_death)
	
	var lm = get_node("/root/LevelManager")
	lm.level_complete.connect(_on_level_complete)

func _on_game_started() -> void:
	if _active_checkpoint and _player:
		_player.global_position = _active_checkpoint.global_position
	else:
		_player.global_position = Vector2(160, 180)

func _on_player_death() -> void:
	await get_tree().create_timer(1.2).timeout
	if _active_checkpoint and _player:
		_player.global_position = _active_checkpoint.global_position
		_player.call("revive")

func _on_checkpoint_activated(cp: Node2D) -> void:
	_active_checkpoint = cp
	checkpoint_activated.emit(cp.global_position)

func _on_terminal_interacted(ability: String) -> void:
	ability_terminal_interacted.emit(ability)

func set_biome(index: int) -> void:
	biome_index = index
	biome_changed.emit(index)
	
	var gm = get_node("/root/GameManager")
	var am = get_node("/root/AudioManager")
	am.play_music(index)

func get_spawn_position() -> Vector2:
	return _active_checkpoint.global_position if _active_checkpoint else Vector2(160, 180)

func _on_level_complete(stage_id: String, time_ms: int, vapor: int, collectibles: int, deaths: int, is_final: bool) -> void:
	var summary = get_node("UI/RunSummary")
	if summary:
		summary.call("show_summary", stage_id, time_ms, vapor, collectibles, deaths, is_final)