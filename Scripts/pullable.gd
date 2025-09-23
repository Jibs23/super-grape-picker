@icon("res://Sprites/Icons/icon_lever.png")
## This an object that cannot be picked up directly. But can be pulled by the player using physics. Such as a lever or sesaw.
## Specifically the part the player can grab and pull.
class_name PullableObject2D extends PickableEntity2D



func _ready():
	_setup()

func _on_picked_up() -> void:
	var direction = (hand.global_position - global_position).normalized()
	var force_strength = 500.0 # Adjust as needed
	apply_central_force(direction * force_strength)
