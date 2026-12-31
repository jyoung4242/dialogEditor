extends Node

var flags: Dictionary[StringName, bool] = {}

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)

func is_set(flag: StringName) -> bool:
	return flags.get(flag, false)

func set_flag(flag: StringName, value: bool = true) -> void:
	if not multiplayer.is_server():
		return
	if value:
		flags[flag] = true
	else:
		flags.erase(flag)
	_sync.rpc(flags)

@rpc("authority", "call_local", "reliable")
func _sync(new_flags: Dictionary) -> void:
	flags.assign(new_flags)

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_sync.rpc_id(id, flags)
