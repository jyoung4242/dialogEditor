class_name DialogueBase
extends Resource

@export_group("Conditions")
## All of these flags must be set.
@export var require_flags: Array[StringName] = []
## None of these flags may be set.
@export var forbid_flags: Array[StringName] = []
## Item id -> how many the team needs (Inventory ids), e.g. cash: 100.
@export var require_items: Dictionary[StringName, int] = {}

@export_group("Effects")
## Set when this is shown / picked / entered.
@export var set_flags: Array[StringName] = []
@export var clear_flags: Array[StringName] = []

func is_met() -> bool:
	var flags := _autoload(&"Flags")
	var inventory := _autoload(&"Inventory")
	for flag in require_flags:
		if not flags.is_set(flag):
			return false
	for flag in forbid_flags:
		if flags.is_set(flag):
			return false
	for item in require_items:
		if not inventory.has_item(item, require_items[item]):
			return false
	return true

func apply_effects() -> void:
	var flags := _autoload(&"Flags")
	for flag in set_flags:
		flags.set_flag(flag, true)
	for flag in clear_flags:
		flags.set_flag(flag, false)

# Looked up at runtime instead of naming the autoload directly, so this script
# always compiles (even in the editor). If it fails to compile, Godot silently
# strips these fields from every dialogue .tres it re-saves.
static func _autoload(autoload_name: StringName) -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node(NodePath(autoload_name))
