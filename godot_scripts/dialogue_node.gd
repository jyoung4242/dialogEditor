class_name DialogueNode
extends DialogueBase

@export var id: StringName = &""
## Checked when this node is entered (after its own effects). The first one whose
## conditions pass jumps straight to its next_id, and this node's lines are skipped.
@export var redirects: Array[DialogueRedirect] = []
## Shown in order. Lines whose conditions fail are skipped.
@export var lines: Array[DialogueLine] = []
## Shown after the lines. Choices whose conditions fail are hidden.
@export var choices: Array[DialogueChoice] = []
## Where to go after the lines when there are no (visible) choices. Empty ends it.
@export var next_id: StringName = &""
