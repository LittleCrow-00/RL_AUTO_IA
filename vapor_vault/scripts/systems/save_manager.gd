extends Node
class_name SaveManager

signal save_updated

const SAVE_PATH: String = "user://save_data.json"

var data: Dictionary = {
	"version": 3,
	"supporter_unlocked": false,
	"supporter_code": "",
	"best_times": {},
	"total_vapor": 0,
	"total_deaths": 0,
	"total_collectibles": 0,
	"unlocked_stages": ["vault_entry"],
	"unlocked_modes": ["normal"],
	"unlocked_palettes": ["green_crt"],
	"active_palette": "green_crt",
	"settings": {
		"screen_shake": true,
		"hitstop": true,
		"crt_effect": true,
		"vsync": true,
		"master_vol": 0.8,
		"music_vol": 0.7,
		"sfx_vol": 0.9
	},
	"stats": {
		"runs_completed": 0,
		"fastest_run_ms": 0,
		"total_playtime_ms": 0
	}
}

func _ready() -> void:
	load()

func load() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_str = file.get_as_text()
		file.close()
		var result = JSON.parse_string(json_str)
		if result.error == OK:
			data = result.data
			_migrate()
		else:
			_reset()
	else:
		_reset()

func _migrate() -> void:
	if not data.has("version") or data["version"] < 3:
		data["version"] = 3
		if not data.has("supporter_unlocked"):
			data["supporter_unlocked"] = false
		if not data.has("supporter_code"):
			data["supporter_code"] = ""
		if not data.has("unlocked_palettes"):
			data["unlocked_palettes"] = ["green_crt"]
		if not data.has("active_palette"):
			data["active_palette"] = "green_crt"
		if not data.has("settings"):
			data["settings"] = {
				"screen_shake": true, "hitstop": true, "crt_effect": true,
				"vsync": true, "master_vol": 0.8, "music_vol": 0.7, "sfx_vol": 0.9
			}
		if not data.has("stats"):
			data["stats"] = {
				"runs_completed": 0, "fastest_run_ms": 0, "total_playtime_ms": 0
			}
		save()

func _reset() -> void:
	data = {
		"version": 3,
		"supporter_unlocked": false,
		"supporter_code": "",
		"best_times": {},
		"total_vapor": 0,
		"total_deaths": 0,
		"total_collectibles": 0,
		"unlocked_stages": ["vault_entry"],
		"unlocked_modes": ["normal"],
		"unlocked_palettes": ["green_crt"],
		"active_palette": "green_crt",
		"settings": {
			"screen_shake": true, "hitstop": true, "crt_effect": true,
			"vsync": true, "master_vol": 0.8, "music_vol": 0.7, "sfx_vol": 0.9
		},
		"stats": {
			"runs_completed": 0, "fastest_run_ms": 0, "total_playtime_ms": 0
		}
	}
	save()

func save() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()
	save_updated.emit()

func add_vapor(amount: int) -> void:
	data["total_vapor"] += amount
	save()

func add_death() -> void:
	data["total_deaths"] += 1
	save()

func add_collectible() -> void:
	data["total_collectibles"] += 1
	save()

func record_completion(stage_id: String, time_ms: int) -> void:
	if not data["best_times"].has(stage_id) or time_ms < data["best_times"][stage_id]:
		data["best_times"][stage_id] = time_ms
	
	data["stats"]["runs_completed"] += 1
	data["stats"]["total_playtime_ms"] += time_ms
	
	if data["stats"]["fastest_run_ms"] == 0 or time_ms < data["stats"]["fastest_run_ms"]:
		data["stats"]["fastest_run_ms"] = time_ms
	
	_unlock_next_stage(stage_id)
	save()

func _unlock_next_stage(current: String) -> void:
	var order = ["vault_entry", "core_01", "core_02", "core_03", "core_04", "core_boss"]
	var idx = order.find(current)
	if idx >= 0 and idx + 1 < order.size():
		var next = order[idx + 1]
		if next not in data["unlocked_stages"]:
			data["unlocked_stages"].append(next)

func unlock_mode(mode_id: String) -> void:
	if mode_id not in data["unlocked_modes"]:
		data["unlocked_modes"].append(mode_id)
		save()

func unlock_palette(palette_id: String) -> void:
	if palette_id not in data["unlocked_palettes"]:
		data["unlocked_palettes"].append(palette_id)
		save()

func set_active_palette(palette_id: String) -> void:
	if palette_id in data["unlocked_palettes"]:
		data["active_palette"] = palette_id
		save()

func try_unlock_supporter(code: String) -> bool:
	var valid_codes = ["VAPOR2024", "SUPPORTER", "GLITCHWAVE", "INDIEDEV"]
	if code in valid_codes:
		data["supporter_unlocked"] = true
		data["supporter_code"] = code
		_unlock_supporter_content()
		save()
		return true
	return false

func _unlock_supporter_content() -> void:
	var extra_palettes = ["amber_crt", "cyan_crt", "magenta_crt", "mono_crt", "true_color"]
	for p in extra_palettes:
		if p not in data["unlocked_palettes"]:
			data["unlocked_palettes"].append(p)
	if "gauntlet" not in data["unlocked_modes"]:
		data["unlocked_modes"].append("gauntlet")
	if "speedrun" not in data["unlocked_modes"]:
		data["unlocked_modes"].append("speedrun")

func is_supporter_unlocked() -> bool:
	return data["supporter_unlocked"]

func get_best_time(stage_id: String) -> int:
	return data["best_times"].get(stage_id, 0)

func get_total_vapor() -> int:
	return data["total_vapor"]

func get_total_deaths() -> int:
	return data["total_deaths"]

func get_total_collectibles() -> int:
	return data["total_collectibles"]

func get_unlocked_stages() -> Array[String]:
	return data["unlocked_stages"]

func get_unlocked_modes() -> Array[String]:
	return data["unlocked_modes"]

func get_unlocked_palettes() -> Array[String]:
	return data["unlocked_palettes"]

func get_active_palette() -> String:
	return data["active_palette"]

func get_setting(key: String) -> Variant:
	return data["settings"].get(key, true)

func set_setting(key: String, value: Variant) -> void:
	if data["settings"].has(key):
		data["settings"][key] = value
		save()

func get_stats() -> Dictionary:
	return data["stats"]