class_name DiaogueBox
extends CanvasLayer

@onready var label: Label = $PanelContainer/MarginContainer/Content/Label
@onready var choices_box: VBoxContainer = $PanelContainer/MarginContainer/Content/Choices

# One button per choice. Clicking one hides them all and calls on_pick(index).
func show_choices(texts: Array, on_pick: Callable) -> void:
	clear_choices()
	for i in texts.size():
		var button := Button.new()
		button.text = texts[i]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 22)
		button.pressed.connect(func():
			clear_choices()
			on_pick.call(i))
		choices_box.add_child(button)
	choices_box.visible = true
	choices_box.get_child(0).grab_focus()

func clear_choices() -> void:
	for child in choices_box.get_children():
		child.queue_free()
	choices_box.visible = false
