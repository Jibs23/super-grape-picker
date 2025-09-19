extends Node
## A manager for all pickable objects in the scene.
class_name PickableObject_Manager2D

var hand: PlayerHand:
	get:
		return GetNodes.nodes["playerHand"]

var pickableObjects: Array:
	get: 
		return get_children()

var pickableScoringObjects: Array:
	get:
		var objects: Array = []
		for child: PickableObject2D in get_children():
			if child.is_in_group("toBeCollected"):
				objects.append(child)
		return objects

func _init():
	GetNodes.add_node(self, "objectManager")
	
func _on_object_in_basket(obj: Node2D) -> void:
	print("Object in basket: %s" % obj.name)
	remove_pickable_object(obj as PickableObject2D)


func remove_pickable_object(obj: PickableObject2D) -> void:
	if obj.beingHeld:
		hand.call_deferred("empty_hand")
	obj.call_deferred("queue_free")
	if obj.is_in_group("toBeCollected"):
		GetNodes.nodes["level"].collectedCount += 1
		obj.remove_from_group("toBeCollected")

func add_pickable_object(obj: PickableObject2D, cord: Vector2) -> void:
	obj.instantiate()
	add_child(obj)
	obj.global_position = cord
