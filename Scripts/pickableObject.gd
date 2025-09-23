@abstract
@icon("res://Sprites/Icons/icon_pickable.png")

## An abstract class for objects that can be picked up by the player and interact with physics.
class_name PickableObject2D extends PickableEntity2D

var objtMan = GetNodes.nodes["objectManager"]
@export var sprite: Sprite2D
@export var maxVelocity: float = 1000.0

signal hit_ground
signal hit_solid
signal hit_object

var addedSignals: Dictionary = {
	hit_ground: "_on_hit_ground",
	hit_solid: "_on_hit_solid",
	hit_object: "_on_hit_object",
}

## Called by the parrentclass to do any additional setup after being added to the scene. Should always be used in the _ready function.
func _setup():
	super() # call the parent class's _setup method
	
	freeze = startFrozen
	Utils.add_signals_from_dictionary(self, addedSignals, self)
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

