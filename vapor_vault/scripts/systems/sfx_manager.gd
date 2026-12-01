extends Node
class_name SFXManager

signal sfx_ready

## Procedural 8-bit/16-bit SFX generator using AudioStreamGenerator
## No external audio files needed — all sounds synthesized at runtime

static var instance: SFXManager = null

var _streams: Dictionary = {}
var _sample_rate: int = 44100
var _master_volume: float = 0.7

func _ready() -> void:
	instance = this
	_process_mode = Node.PROCESS_MODE_ALWAYS
	generate_all()
	sfx_ready.emit()

func generate_all() -> void:
	_streams["jump"] = _gen_jump()
	_streams["dash"] = _gen_dash()
	_streams["land"] = _gen_land()
	_streams["hurt"] = _gen_hurt()
	_streams["death"] = _gen_death()
	_streams["vapor"] = _gen_vapor()
	_streams["ability"] = _gen_ability()
	_streams["ui_click"] = _gen_ui_click()
	_streams["ui_hover"] = _gen_ui_hover()
	_streams["win"] = _gen_win()

func play(name: String, pitch_var: float = 0.05) -> AudioStreamPlayer:
	var base_stream = _streams.get(name)
	if not base_stream:
		return null
	
	var player = AudioStreamPlayer.new()
	player.bus = "SFX"
	player.stream = base_stream.duplicate()
	player.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	player.volume_db = linear_to_db(_master_volume)
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free.bind())
	return player

func play_at_position(name: String, position: Vector2, pitch_var: float = 0.05) -> AudioStreamPlayer2D:
	var base_stream = _streams.get(name)
	if not base_stream:
		return null
	
	var player = AudioStreamPlayer2D.new()
	player.stream = base_stream.duplicate()
	player.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	player.volume_db = linear_to_db(_master_volume)
	player.position = position
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free.bind())
	return player

func set_master_volume(vol: float) -> void:
	_master_volume = clamp(vol, 0.0, 1.0)

func get_stream(name: String) -> AudioStreamGenerator:
	return _streams.get(name)

# ========== WAVEFORM GENERATORS ==========

func _gen_jump() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.15
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = lerp(440.0, 880.0, t)  # A4 to A5
		var env = pow(1.0 - t, 2.0)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.3
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_dash() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.1
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = lerp(220.0, 880.0, t)
		var noise = (randf() * 2.0 - 1.0) * 0.5
		var tone = sin(2.0 * PI * freq * t / _sample_rate * i) * 0.3
		var env = pow(1.0 - t, 1.5)
		var val = (tone + noise) * env
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_land() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.08
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = 110.0  # A2
		var env = pow(1.0 - t, 3.0)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.4
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_hurt() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.3
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = lerp(440.0, 110.0, t)
		var noise = (randf() * 2.0 - 1.0) * 0.3 * (1.0 - t)
		var tone = sin(2.0 * PI * freq * t / _sample_rate * i) * 0.4
		var env = pow(1.0 - t, 2.0)
		var val = (tone + noise) * env
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_death() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.8
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = lerp(880.0, 55.0, pow(t, 1.5))
		var vibrato = sin(2.0 * PI * 10.0 * t) * 0.1
		var tone = sin(2.0 * PI * (freq + vibrato) * t / _sample_rate * i) * 0.3
		var noise = (randf() * 2.0 - 1.0) * 0.2 * (1.0 - t)
		var env = pow(1.0 - t, 1.5)
		var val = (tone + noise) * env
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_vapor() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.4
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	# Pentatonic: C5, D5, E5, G5, A5
	var notes = [523.25, 587.33, 659.25, 783.99, 880.00]
	
	for i in range(samples):
		var t = i / float(samples)
		var note_idx = int(t * notes.size()) % notes.size()
		var freq = notes[note_idx]
		var env = pow(1.0 - t, 1.0)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.25
		# Add harmonic
		val += sin(2.0 * PI * freq * 2.0 * t / _sample_rate * i) * env * 0.1
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_ability() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.5
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	# Major arpeggio: C4, E4, G4, C5
	var notes = [261.63, 329.63, 392.00, 523.25]
	var note_dur = duration / notes.size()
	
	for i in range(samples):
		var t = i / float(samples)
		var note_idx = min(int(t / note_dur), notes.size() - 1)
		var freq = notes[note_idx]
		var note_t = (t - note_idx * note_dur) / note_dur
		var env = pow(1.0 - note_t, 1.5)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.3
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_ui_click() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.05
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = 1000.0
		var env = pow(1.0 - t, 4.0)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.2
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_ui_hover() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 0.02
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = i / float(samples)
		var freq = 2000.0
		var env = pow(1.0 - t, 6.0)
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.1
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen

func _gen_win() -> AudioStreamGenerator:
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	var data = PackedFloat32Array()
	var duration = 1.0
	var samples = int(duration * _sample_rate)
	data.resize(samples * 2)
	
	# Victory fanfare: C5, E5, G5, C6
	var seq = [
		{ "freq": 523.25, "dur": 0.15 },  # C5
		{ "freq": 659.25, "dur": 0.15 },  # E5
		{ "freq": 783.99, "dur": 0.15 },  # G5
		{ "freq": 1046.50, "dur": 0.4 },  # C6 (hold)
	]
	
	for i in range(samples):
		var t = i / float(samples)
		var accum = 0.0
		var freq = 523.25
		var env = 1.0
		
		for note in seq:
			accum += note["dur"]
			if t <= accum:
				freq = note["freq"]
				var note_t = (t - (accum - note["dur"])) / note["dur"]
				env = 1.0 - note_t * 0.5
				break
		
		var val = sin(2.0 * PI * freq * t / _sample_rate * i) * env * 0.25
		# Add harmony
		val += sin(2.0 * PI * freq * 1.5 * t / _sample_rate * i) * env * 0.1
		data[i * 2] = val
		data[i * 2 + 1] = val
	
	gen.push_data(data)
	return gen