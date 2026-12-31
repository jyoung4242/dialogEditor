class_name DialogueChoice
extends DialogueBase

@export var text: String = ""
## Node to go to when picked. Empty ends the conversation.
@export var next_id: StringName = &""
