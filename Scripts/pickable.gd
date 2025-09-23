@abstract
class_name PickableEntity2D extends RigidBody2D

@export var hitBox: CollisionShape2D
var hand = GetNodes.nodes["playerHand"]
@export var startFrozen: bool = false
var activated: bool = !startFrozen
var beingHeld: bool:
	get: return hand.pickedObject == self as bool

signal unfrozen
signal dropped
signal picked_up
signal mouseHover(isHover: bool)

var signals:Dictionary = {
	picked_up: "_on_picked_up",
	dropped: "_on_dropped",
	mouseHover: "_on_mouseHover",
	body_shape_entered: "_on_body_shape_entered",
	unfrozen: "_on_unfrozen"
}

func _setup():
	Utils.add_signals_from_dictionary(self, signals, self)

## When the object is picked up by the player.
func _on_picked_up() -> void:
	pass

## When the object is dropped by the player, after being picked up.
func _on_dropped() -> void:
	pass

## When the mouse's pick area is hovering over the object.
func _on_mouseHover(_isHover: bool) -> void:
	pass
