extends CanvasLayer

## Settings menu - audio, video, gameplay options

@onready var overlay: ColorRect = get_node("Overlay")
@onready var master_vol: HSlider = get_node("Panel/MasterVolume")
@onready var music_vol: HSlider = get_node("Panel/MusicVolume")
@onready var sfx_vol: HSlider = get_node("Panel/SFXVolume")
@onready var screen_shake_cb: CheckBox = get_node("Panel/ScreenShake")
@onready var hitstop_cb: CheckBox = get_node("Panel/Hitstop")
@onready var crt_cb: CheckBox = get_node("Panel/CRTEffect")
@onready var vsync_cb: CheckBox = get_node("Panel/VSync")
@onready var close_btn: Button = get_node("Panel/CloseBtn")

func _ready() -> void:
	overlay.gui_input.connect(_on_overlay_gui_input)
	close_btn.pressed.connect(hide)
	close_btn.pressed.connect(_play_click)
	close_btn.mouse_entered.connect(_play_hover)
	
	var sliders = [master_vol, music_vol, sfx_vol]
	for s in sliders:
		s.drag_ended.connect(_play_click)
	
	var checkboxes = [screen_shake_cb, hitstop_cb, crt_cb, vsync_cb]
	for cb in checkboxes:
		cb.toggled.connect(_play_click)
		cb.mouse_entered.connect(_play_hover)
	
	master_vol.value_changed.connect(_on_master_vol)
	music_vol.value_changed.connect(_on_music_vol)
	sfx_vol.value_changed.connect(_on_sfx_vol)
	screen_shake_cb.toggled.connect(_on_screen_shake)
	hitstop_cb.toggled.connect(_on_hitstop)
	crt_cb.toggled.connect(_on_crt)
	vsync_cb.toggled.connect(_on_vsync)
	
	_load_settings()

func _load_settings() -> void:
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err == OK:
		master_vol.value = config.get_value("audio", "master", 0.8)
		music_vol.value = config.get_value("audio", "music", 0.7)
		sfx_vol.value = config.get_value("audio", "sfx", 0.9)
		screen_shake_cb.button_pressed = config.get_value("gameplay", "screen_shake", true)
		hitstop_cb.button_pressed = config.get_value("gameplay", "hitstop", true)
		crt_cb.button_pressed = config.get_value("video", "crt", true)
		vsync_cb.button_pressed = config.get_value("video", "vsync", true)
	_apply_settings()

func _save_settings() -> void:
	var config = ConfigFile.new()
	config.set_value("audio", "master", master_vol.value)
	config.set_value("audio", "music", music_vol.value)
	config.set_value("audio", "sfx", sfx_vol.value)
	config.set_value("gameplay", "screen_shake", screen_shake_cb.button_pressed)
	config.set_value("gameplay", "hitstop", hitstop_cb.button_pressed)
	config.set_value("video", "crt", crt_cb.button_pressed)
	config.set_value("video", "vsync", vsync_cb.button_pressed)
	config.save("user://settings.cfg")

func _apply_settings() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),
		linear_to_db(master_vol.value))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"),
		linear_to_db(music_vol.value))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"),
		linear_to_db(sfx_vol.value))
	
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_cb.button_pressed else DisplayServer.VSYNC_DISABLED
	)

func _on_overlay_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		hide()

func _on_master_vol(val: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(val))
	_save_settings()

func _on_music_vol(val: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(val))
	_save_settings()

func _on_sfx_vol(val: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(val))
	_save_settings()

func _on_screen_shake(enabled: bool) -> void:
	_save_settings()

func _on_hitstop(enabled: bool) -> void:
	_save_settings()

func _on_crt(enabled: bool) -> void:
	var crt = get_node("/root/MainLevel/Shaders/CRTEffect")
	if crt:
		crt.visible = enabled
	_save_settings()

func _on_vsync(enabled: bool) -> void:
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	)
	_save_settings()

func show() -> void:
	visible = true
	_load_settings()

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