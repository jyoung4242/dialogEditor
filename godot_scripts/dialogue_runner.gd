class_name DialogueRunner
extends RefCounted

const MAX_REDIRECTS := 32   # stops two nodes redirecting to each other forever

var tree: DialogueTree
var node: DialogueNode
var _line_index := -1

# Returns false if no start node's conditions pass (nothing to say).
func start(new_tree: DialogueTree) -> bool:
	tree = new_tree
	return _enter(tree.find_start())

# The next line this node shows, or null when its lines are used up.
func next_line() -> DialogueLine:
	while true:
		_line_index += 1
		if _line_index >= node.lines.size():
			return null
		var line := node.lines[_line_index]
		if line and line.is_met():
			line.apply_effects()
			return line
	return null

# Choices the player can see right now.
func choices() -> Array[DialogueChoice]:
	var visible: Array[DialogueChoice] = []
	for choice in node.choices:
		if choice and choice.is_met():
			visible.append(choice)
	return visible

# Returns false if the conversation ended.
func choose(choice: DialogueChoice) -> bool:
	choice.apply_effects()
	return _enter(tree.find(choice.next_id))

# Follow next_id after the lines. Returns false if the conversation ended.
func continue_on() -> bool:
	return _enter(tree.find(node.next_id))

# Entering a node applies its effects first, then checks its redirects
# (same order as the dialogue editor's playtest).
func _enter(new_node: DialogueNode, depth: int = 0) -> bool:
	node = new_node
	_line_index = -1
	if node == null:
		return false
	node.apply_effects()
	for redirect in node.redirects:
		if redirect and redirect.is_met():
			redirect.apply_effects()
			if depth >= MAX_REDIRECTS:
				push_error("Dialogue redirect loop at node '%s'" % node.id)
				return false
			return _enter(tree.find(redirect.next_id), depth + 1)
	return true
