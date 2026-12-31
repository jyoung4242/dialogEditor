class_name DialogueTree
extends Resource

## Where a conversation can start. The first id whose node conditions pass is
## used, so put the most specific first and a plain fallback last.
@export var start_ids: Array[StringName] = []
@export var nodes: Array[DialogueNode] = []

func find(id: StringName) -> DialogueNode:
	for node in nodes:
		if node and node.id == id:
			return node
	return null

func find_start() -> DialogueNode:
	for id in start_ids:
		var node := find(id)
		if node and node.is_met():
			return node
	return null
