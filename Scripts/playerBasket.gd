@icon("res://Sprites/Icons/icon_basket.png")
extends Node2D
class_name PlayerBasket2D

var sprite: Sprite2D
var scoreArea: Area2D
signal object_in_basket(obj: Node2D)

## The markers indicating where on the screen the basket should snap to.
@export_group("points")
@export var point1: Marker2D
@export var point2: Marker2D
@export var pointDefault: Marker2D

func _init():
	GetNodes.add_node(self, "playerBasket")
	Utils.add_signal(self, "object_in_basket",self , "_on_object_in_basket")

func _ready():
	position = pointDefault.position

func _physics_process(_delta):
	if !Input: return
	if Input.is_action_just_pressed("basket_p1"):
		snap_to_point(1)
	if Input.is_action_just_pressed("basket_p2"):
		snap_to_point(2)

	if Input.is_action_just_released("basket_p1") and Input.is_action_pressed("basket_p2"):
		snap_to_point(2)
	elif Input.is_action_just_released("basket_p2") and Input.is_action_pressed("basket_p1"):
		snap_to_point(1)
	elif Input.is_action_just_released("basket_p1"):
		snap_to_point(0)
	elif Input.is_action_just_released("basket_p2"):
		snap_to_point(0)


func snap_to_point(point: int) -> void:
	var new_position: Vector2
	match point:
		0:
			new_position = pointDefault.position
		1:
			new_position = point1.position
		2:
			new_position = point2.position
	var tween = create_tween().tween_property(self, "position", new_position, 0.2)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

## Triggers when a pickable object enters the basket's scoring area.
func _on_object_in_basket(_obj: PickableObject2D) -> void:
	pass

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is not PickableObject2D: return
	emit_signal("object_in_basket", body)
