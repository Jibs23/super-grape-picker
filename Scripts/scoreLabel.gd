extends Label
class_name ScoreLabel2D

var objtMan: PickableObject_Manager2D
var level: Level2D:
	get:
		return GetNodes.nodes["level"]
var maxToBeCollected: int:
	get:
		return level.maxToBeCollected
	
var collectedCount: int:
	get:
		return level.collectedCount


func _init():
	GetNodes.add_node(self, "scoreLabel")

func _ready():
	objtMan = GetNodes.nodes["objectManager"]

func update_score() -> void:
	var new_text: String = "%d / %d" % [collectedCount, maxToBeCollected]
	if text == new_text: return
	text = new_text
