extends Node

## Simple JSON save system for progress, vapor, abilities, stats

const SAVE_PATH: String = "user://save.json"

var data: Dictionary = {
	"version": 1,
	"vapor": 0,
	"abilities": {
		"dash": false,
		"wall_kick": false,
		"glide": false
	},
	"unlocked_palettes": ["green_crt"],
	"active_palette": "green_crt",
	"best_time": 0,
	"death_count": 0,
	"vapor_collected_total": 0,
	"glitch_gauntlet_best": {},
	"supporter_owned": false
}

func _ready() -> void:
	load_game()

func load_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_str: String = file.get_as_text()
		file.close()
		var parsed = JSON.parse_string(json_str)
		if parsed.error == OK:
			data = parsed.data
			_merge_missing_keys()
	else:
		save_game()

func _merge_missing_keys() -> void:
	var default_data = {
		"version": 1,
		"vapor": 0,
		"abilities": {"dash": false, "wall_kick": false, "glide": false},
		"unlocked_palettes": ["green_crt"],
		"active_palette": "green_crt",
		"best_time": 0,
		"death_count": 0,
		"vapor_collected_total": 0,
		"glitch_gauntlet_best": {},
		"supporter_owned": false
	}
	for key in default_data:
		if not data.has(key):
			data[key] = default_data[key]

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func add_vapor(amount: int) -> void:
	data["vapor"] += amount
	data["vapor_collected_total"] += amount
	save_game()

func spend_vapor(amount: int) -> bool:
	if data["vapor"] >= amount:
		data["vapor"] -= amount
		save_game()
		return true
	return false

func unlock_ability(name: String) -> void:
	if data["abilities"].has(name):
		data["abilities"][name] = true
		save_game()

func has_ability(name: String) -> bool:
	return data["abilities"].get(name, false)

func unlock_palette(name: String) -> void:
	if name not in data["unlocked_palettes"]:
		data["unlocked_palettes"].append(name)
		save_game()

func set_active_palette(name: String) -> void:
	if name in data["unlocked_palettes"]:
		data["active_palette"] = name
		save_game()

func record_death() -> void:
	data["death_count"] += 1
	save_game()

func record_completion(time_ms: int) -> void:
	if data["best_time"] == 0 or time_ms < data["best_time"]:
		data["best_time"] = time_ms
		save_game()

func record_gauntlet_time(level: String, time_ms: int) -> void:
	if not data["glitch_gauntlet_best"].has(level) or time_ms < data["glitch_gauntlet_best"][level]:
		data["glitch_gauntlet_best"][level] = time_ms
		save_game()

func set_supporter_owned(owned: bool) -> void:
	data["supporter_owned"] = owned
	save_game()