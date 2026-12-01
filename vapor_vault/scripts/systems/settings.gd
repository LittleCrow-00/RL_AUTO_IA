extends Node
class_name Settings

signal screen_shake_changed(enabled: bool)
signal hitstop_changed(enabled: bool)
signal crt_changed(enabled: bool)
signal vsync_changed(enabled: bool)

var screen_shake_enabled: bool = true
var hitstop_enabled: bool = true
var crt_enabled: bool = true
var vsync_enabled: bool = true

func _ready() -> void:
	_load()

func _load() -> void:
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err == OK:
		screen_shake_enabled = config.get_value("gameplay", "screen_shake", true)
		hitstop_enabled = config.get_value("gameplay", "hitstop", true)
		crt_enabled = config.get_value("video", "crt", true)
		vsync_enabled = config.get_value("video", "vsync", true)
	_apply_vsync()

func _save() -> void:
	var config = ConfigFile.new()
	config.set_value("gameplay", "screen_shake", screen_shake_enabled)
	config.set_value("gameplay", "hitstop", hitstop_enabled)
	config.set_value("video", "crt", crt_enabled)
	config.set_value("video", "vsync", vsync_enabled)
	config.save("user://settings.cfg")

func set_screen_shake(enabled: bool) -> void:
	screen_shake_enabled = enabled
	screen_shake_changed.emit(enabled)
	_save()

func set_hitstop(enabled: bool) -> void:
	hitstop_enabled = enabled
	hitstop_changed.emit(enabled)
	_save()

func set_crt(enabled: bool) -> void:
	crt_enabled = enabled
	crt_changed.emit(enabled)
	_save()

func set_vsync(enabled: bool) -> void:
	vsync_enabled = enabled
	vsync_changed.emit(enabled)
	_apply_vsync()
	_save()

func get_screen_shake() -> bool:
	return screen_shake_enabled

func get_hitstop() -> bool:
	return hitstop_enabled

func get_crt() -> bool:
	return crt_enabled

func get_vsync() -> bool:
	return vsync_enabled

func _apply_vsync() -> void:
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	)