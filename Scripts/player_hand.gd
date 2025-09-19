@icon("res://Sprites/Icons/icon_hand.png")
extends Node2D
## A class for the player hand that follows the mouse cursor and interacts with pickable objects.
class_name PlayerHand

@export var sprite: Sprite2D
@export var pickArea: Area2D
@export var holdingArea: Node2D

var heldObject: PickableObject2D:
	get: 
		if holdingArea.get_child_count() == 1: return holdingArea.get_child(0) as PickableObject2D
		elif holdingArea.get_child_count() > 1:
			push_error("Holding area should have exactly one child when getting heldObject, but has %d" % holdingArea.get_child_count())
			return null
		else: 
			return null
	set(value):
		if heldObject:
			empty_hand()
		heldObject = value

func _init():
	GetNodes.add_node(self, "playerHand")

func _physics_process(_delta):
	var mousePos: Vector2 = get_global_mouse_position()
	global_position = mousePos
	if Input.is_action_just_pressed("mouse_pick"):
		if hoveringPickableObjects.size() == 0: return
		add_to_hand(decide_closest_object())
	if Input.is_action_just_released("mouse_pick"):
		empty_hand()

#func _ready():
	#Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func add_to_hand(obj: PickableObject2D):
	if obj == null: return
	obj.get_parent().remove_child(obj)
	holdingArea.add_child(obj)
	heldObject.position = Vector2.ZERO
	heldObject.linear_velocity = Vector2.ZERO
	heldObject.freeze = true
	heldObject.activated = true
	heldObject.hit_solid.connect(_on_held_object_hit_solid)
	heldObject.emit_signal("picked_up")

func _on_held_object_hit_solid():
	call_deferred("empty_hand")

func empty_hand():
	if !heldObject: return
	var dropObj = heldObject
	holdingArea.remove_child(heldObject)
	GetNodes.nodes["objectManager"].add_child(dropObj)
	dropObj.position = global_position
	dropObj.freeze = false
	dropObj.hit_solid.disconnect(_on_held_object_hit_solid)
	dropObj.emit_signal("dropped")

## The pickable object currently being hovered over by the player hand.
var hoveringPickableObjects: Array[PickableObject2D] = []

func add_to_hovering(obj: PickableObject2D) -> void:
	if hoveringPickableObjects.has(obj): return
	hoveringPickableObjects.append(obj)
	obj.emit_signal("mouseHover", true)

func remove_from_hovering(obj: PickableObject2D) -> void:
	if !hoveringPickableObjects.has(obj): return
	hoveringPickableObjects.erase(obj)
	obj.emit_signal("mouseHover", false)

func _on_pick_area_body_shape_entered(_body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	add_to_hovering(body)

func _on_pick_area_body_shape_exited(_body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if body == heldObject: return
	remove_from_hovering(body)

## Returns the closest pickable object from the hoveringPickableObjects array relative to the pickArea.
func decide_closest_object() -> PickableObject2D:
	var mousePos: Vector2 = get_global_mouse_position()
	if hoveringPickableObjects.size() == 0: return null
	if hoveringPickableObjects.size() == 1: return hoveringPickableObjects[0]
	var closest: PickableObject2D = hoveringPickableObjects[0]
	var closest_distance: float = mousePos.distance_to(closest.global_position)
	for obj in hoveringPickableObjects:
		var dist: float = mousePos.distance_to(obj.global_position)
		if dist < closest_distance:
			closest = obj
			closest_distance = dist
	return closest
