extends Node

signal door_availability_changed(available: bool)

var door_available := false

@onready var _preview := $RoomPreview
@onready var _memory := $MemoryQuestion
@onready var _recovery := _preview.room.get_node("Recovery") as EnvironmentRecovery
@onready var _entry := _recovery.get_node("Entry") as Marker3D


func _enter_tree() -> void:
	# The shared player must start with the pointer free, before its _ready runs.
	$RoomPreview/Display/Surface/World/Player.set_narrative_locked(true)


func _ready() -> void:
	restart_opening()


func restart_opening() -> void:
	_preview.player.set_narrative_locked(true)
	_recovery.set_narrative_suspended(true)
	_preview.player.restore_recovery_pose(_entry.global_transform)
	_memory.restart()
	_set_door_available(false)


func _on_memory_finished() -> void:
	# Discard pending gameplay input while the narrative lock is still active.
	Input.flush_buffered_events()
	_recovery.set_narrative_suspended(false)
	_preview.player.set_narrative_locked(false)
	_set_door_available(true)


func _set_door_available(available: bool) -> void:
	if door_available == available:
		return
	door_available = available
	door_availability_changed.emit(available)
