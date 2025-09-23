extends PickableObject2D
class_name Berry2D

var isSplat: bool = false
@export var timePenalty: int = 10

func _on_hit_ground() -> void:
	splat()

func splat():
	isSplat = true

func _ready():
	_setup()
