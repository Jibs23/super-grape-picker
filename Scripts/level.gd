
class_name Level2D extends Node2D

@export var collectedCount: int:
	set(value):
		if value == maxToBeCollected:
			level_complete()
		collectedCount = value
		GetNodes.nodes["scoreLabel"].update_score()

signal level_started
signal level_completed

var signals: Dictionary = {
	level_started: "_on_level_started",
	level_completed: "_on_level_completed",
}

func _init():
	GetNodes.add_node(self, "level")
	Utils.add_signals_from_dictionary(self, signals,self)

var maxToBeCollected: int

func _set_maxToBeCollected() -> void:
	maxToBeCollected = get_tree().get_nodes_in_group("toBeCollected").size()

func _ready():
	_set_maxToBeCollected()
	GetNodes.nodes["scoreLabel"].update_score()
	level_start()

func level_start():
	emit_signal("level_started")

func level_complete():
	emit_signal("level_completed")

## Triggered when the level is started.
func _on_level_started() -> void:
	pass

## Triggered when the level is completed.
func _on_level_completed() -> void:
	pass
