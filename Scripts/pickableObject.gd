extends RigidBody2D

## An abstract class for objects that can be picked up by the player and interact with physics.
class_name PickableObject2D

var activated: bool = false
var hand = GetNodes.nodes["playerHand"]
var objtMan = GetNodes.nodes["objectManager"]
var beingHeld:
	get: return hand.heldObject == self as bool
@export var sprite: Sprite2D
@export var hitBox: CollisionShape2D
@export var maxVelocity: float = 1000.0


signal hit_ground
signal hit_solid
signal hit_object
signal picked_up
signal dropped
signal unfrozen
signal mouseHover(isHover: bool)

var signals:Dictionary = {
	hit_ground: "_on_hit_ground",
	hit_solid: "_on_hit_solid",
	hit_object: "_on_hit_object",
	picked_up: "_on_picked_up",
	dropped: "_on_dropped",
	mouseHover: "_on_mouseHover",
	body_shape_entered: "_on_body_shape_entered",
	unfrozen: "_on_unfrozen"
}

func _init():
	Utils.add_signals_from_dictionary(self, signals, self)
	var keepOnScreen = KeepOnScreen2D.new()
	add_child(keepOnScreen)

func _physics_process(_delta):
	_calculate_physics()

func _calculate_physics():
	if !activated or freeze: return
	if linear_velocity.length() > maxVelocity:
		linear_velocity = linear_velocity.normalized() * maxVelocity


func _on_body_shape_entered(_body_rid: RID, body: Node, _body_shape_index: int, _local_shape_index: int) -> void:
	if body is PickableObject2D:
		emit_signal("hit_object")
		if !body.activated:
			body.call_deferred("unfreeze")
	elif body.is_in_group("Solid"):
		emit_signal("hit_solid")
		if body.is_in_group("Ground"):
			emit_signal("hit_ground")

## Called when the object is first activated, from its starting position.
func unfreeze() -> void:
	if activated: return
	activated = true
	freeze = false
	print("Activated: %s" % name)

## When the object hits the ground.
func _on_hit_ground() -> void:
	pass

## When the object collides with a solid surface, that is not the ground.
func _on_hit_solid() -> void:
	pass

## When the object collides with another pickable object.
func _on_hit_object() -> void:
	pass

## When the object is picked up by the player.
func _on_picked_up() -> void:
	pass

## When the object is dropped by the player, after being picked up.
func _on_dropped() -> void:
	pass



## When the mouse's pick area is hovering over the object.
func _on_mouseHover(isHover: bool) -> void:
	if beingHeld: 
		hitBox.debug_color = Color("#00ff0059")
	elif isHover:
		hitBox.debug_color = Color("#0064d5a9")
	else:
		hitBox.debug_color = Color("#0099b36b")
