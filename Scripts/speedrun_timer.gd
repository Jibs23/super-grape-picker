@icon("res://Sprites/Icons/icon_time.png")
extends Label
class_name SpeedrunTimer

var timerStarted: bool = false
var timeElapsed: float = 0.0
var minutes: int:
	get:
		return int(timeElapsed / 60)
var seconds: int:
	get:
		return int(timeElapsed) % 60
var milliseconds: int:
	get:
		return int((timeElapsed - int(timeElapsed)) * 100)

func _init():
	set_process(false)
	GetNodes.add_node(self, "timer")
	Utils.add_signal(GetNodes.nodes["level"], "level_started", self, "_on_level_started")
	Utils.add_signal(GetNodes.nodes["level"], "level_completed", self, "_on_level_completed")

func add_time_penalty(penalty: int) -> void:
	timeElapsed += penalty
	print("Time penalty added: %d seconds" % penalty)

func start_timer() -> void:
	timerStarted = true
	set_process(true)

func stop_timer() -> void:
	timerStarted = false
	timeElapsed = 0.0
	set_process(false)

func pause_timer() -> void:
	set_process(false)

func _process(delta: float) -> void:
	timeElapsed += delta
	text = "%02d:%02d.%02d" % [minutes, seconds, milliseconds]

func _on_level_started() -> void:
	start_timer()

func _on_level_completed() -> void:
	print("Level completed in %02d:%02d.%02d" % [minutes, seconds, milliseconds])
	pause_timer()

func _on_level_failed() -> void:
	pause_timer()
