extends Node
class_name Juice

signal hitstop_started(duration: float)
signal hitstop_ended
signal shake_added(amount: float)

static var instance: Juice = null

var _hitstop_timer: GTimer = null
var _hitstop_active: bool = false
var _pending_hitstops: Array[float] = []
var _time_scale_stack: Array[float] = [1.0]

func _ready() -> void:
	instance = this
	_process_mode = Node.PROCESS_MODE_ALWAYS

func hitstop(duration: float) -> void:
	if duration <= 0.0:
		return
	
	if _hitstop_active:
		_pending_hitstops.append(duration)
		return
	
	_hitstop_active = true
	_time_scale_stack.append(Engine.time_scale)
	Engine.time_scale = 0.01
	
	hitstop_started.emit(duration)
	
	_hitstop_timer = create_timer(duration, true, false, true)
	_hitstop_timer.timeout.connect(_on_hitstop_timeout.bind(duration))

func _on_hitstop_timeout(duration: float) -> void:
	_hitstop_active = false
	
	var prev_scale = _time_scale_stack.pop_back() if _time_scale_stack.size() > 0 else 1.0
	Engine.time_scale = prev_scale
	
	hitstop_ended.emit()
	
	if _pending_hitstops.size() > 0:
		var next = _pending_hitstops.pop_front()
		hitstop(next)

func add_shake(amount: float) -> void:
	shake_added.emit(amount)

func pause_hitstop() -> void:
	if _hitstop_timer and _hitstop_timer.time_left > 0.0:
		_hitstop_timer.pause()

func resume_hitstop() -> void:
	if _hitstop_timer and _hitstop_timer.paused:
		_hitstop_timer.resume()

func is_hitstop_active() -> bool:
	return _hitstop_active