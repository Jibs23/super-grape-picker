extends Node
class_name NodeGetter
var nodes: Dictionary = {}

func add_node(node: Node, assignName: String) -> void:
	nodes[assignName] = node
