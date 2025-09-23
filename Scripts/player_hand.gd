@icon("res://Sprites/Icons/icon_hand.png")
extends Node2D
## A class for the player hand that follows the mouse cursor and interacts with pickable objects.
class_name PlayerHand

@export var sprite: Sprite2D
@export var pickArea: Area2D
@export var holdingArea: Node2D
@onready var pulley: Node2D = get_node("PullAnchor/Pulley") as PinJoint2D

var pulledObject: PullableObject2D:
	get: 
		if pulley.node_b == NodePath(""): return null
		return get_node(pulley.node_b) as PullableObject2D

var pickedObject: Variant:
	get: 
		if pulledObject:
			return pulledObject as PullableObject2D
		if holdingArea.get_child_count() > 0: 
			if holdingArea.get_child_count() > 1:
				push_error("Holding area should have exactly one child when getting pickedObject, but has %d" % holdingArea.get_child_count())
			return holdingArea.get_child(0) as PickableObject2D
		else: 
			return null
	set(value):
		if pickedObject:
			empty_hand()
		pickedObject = value

func _init():
	GetNodes.add_node(self, "playerHand")

func _physics_process(_delta):
	var mousePos: Vector2 = get_global_mouse_position()
	global_position = mousePos
	if Input.is_action_just_pressed("mouse_pick"):
		if hoveringPickableEnteties.size() == 0: return
		var closest = decide_closest_object()
		add_to_hand(closest)
	if Input.is_action_just_released("mouse_pick"):
		empty_hand()

#func _ready():
	#Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _hold_object(obj: PickableObject2D) -> void:
	obj.get_parent().remove_child(obj)
	holdingArea.add_child(obj)
	pickedObject.position = Vector2.ZERO
	pickedObject.linear_velocity = Vector2.ZERO
	pickedObject.freeze = true
	pickedObject.activated = true
	pickedObject.hit_solid.connect(_on_held_object_hit_solid)
	pickedObject.emit_signal("picked_up")

func _pull_object(obj: PullableObject2D) -> void:
	pulley.node_b = obj.get_path()
	obj.emit_signal("picked_up")

func add_to_hand(obj: PickableEntity2D):
	if obj == null: return
	if pickedObject: return
	if obj is PullableObject2D: _pull_object(obj as PullableObject2D)
	elif obj is PickableObject2D: _hold_object(obj as PickableObject2D)

func _on_held_object_hit_solid():
	call_deferred("empty_hand")


func empty_hand():
	if !pickedObject: return
	if pickedObject and pickedObject is PullableObject2D:
		pickedObject.emit_signal("dropped")
		pulley.node_b = NodePath("") # Disconnect the pulley
	elif pickedObject and pickedObject is PickableObject2D: 
		var dropObj = pickedObject
		holdingArea.remove_child(pickedObject)
		GetNodes.nodes["objectManager"].add_child(dropObj)
		dropObj.position = global_position
		dropObj.freeze = false
		dropObj.hit_solid.disconnect(_on_held_object_hit_solid)
		dropObj.emit_signal("dropped")
	else:
		push_warning("No object to drop from hand.")
	pickedObject = null


## The pickable objects currently being hovered over by the player hand.
var hoveringPickableEnteties: Array[PickableEntity2D] = []


func _modify_hovering(obj: PickableEntity2D, add: bool) -> void:
	if add:
		add_to_hovering(obj)
	else:
		remove_from_hovering(obj)
	if obj.has_signal("mouseHover"):
		obj.emit_signal("mouseHover", add)
	else: push_warning("Object %s does not have the mouseHover signal." % obj.name)

func add_to_hovering(obj: PickableEntity2D) -> void:
	if hoveringPickableEnteties.has(obj): return
	hoveringPickableEnteties.append(obj)

func remove_from_hovering(obj: PickableEntity2D) -> void:
	if !hoveringPickableEnteties.has(obj): return
	hoveringPickableEnteties.erase(obj)

func _on_pick_area_body_shape_entered(_body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	_modify_hovering(body as PickableEntity2D, true)

func _on_pick_area_body_shape_exited(_body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if body == pickedObject: return
	_modify_hovering(body as PickableEntity2D, false)

## Returns the closest pickable object from the hoveringPickableEnteties array relative to the pickArea.
func decide_closest_object() -> PickableEntity2D:
	var mousePos: Vector2 = get_global_mouse_position()
	if hoveringPickableEnteties.size() == 0: return null
	if hoveringPickableEnteties.size() == 1: return hoveringPickableEnteties[0]
	var closest: PickableEntity2D = hoveringPickableEnteties[0]
	var closest_distance: float = mousePos.distance_to(closest.global_position)
	for obj in hoveringPickableEnteties:
		var dist: float = mousePos.distance_to(obj.global_position)
		if dist < closest_distance:
			closest = obj
			closest_distance = dist
	return closest
