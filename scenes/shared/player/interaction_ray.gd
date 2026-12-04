class_name InteractionRay
extends RayCast3D

signal prompt_changed(label: String)

const INTERACT_ACTION := &"interact"

@export_range(0.1, 10.0, 0.1, "or_greater", "suffix:m") var interaction_distance := 2.5

var _gameplay_input_available := false
var _pending_presses := 0
var _target: Interactable
var _prompt_label := ""


func set_gameplay_input_available(available: bool) -> void:
	if _gameplay_input_available == available:
		return
	_gameplay_input_available = available
	if not available:
		_pending_presses = 0
		_set_target(null)


func _unhandled_input(event: InputEvent) -> void:
	if _can_interact() and event.is_action_pressed(INTERACT_ACTION):
		_pending_presses += 1
		get_viewport().set_input_as_handled()


func _physics_process(_delta: float) -> void:
	_refresh_target()
	var presses := _pending_presses
	_pending_presses = 0
	for _press in range(presses):
		if not is_instance_valid(_target):
			break
		_target.interact()
		_refresh_target()


func _can_interact() -> bool:
	return _gameplay_input_available and get_viewport().get_camera_3d() == get_parent()


func _refresh_target() -> void:
	_set_target(_find_target() if _can_interact() else null)


func _find_target() -> Interactable:
	target_position = Vector3.FORWARD * interaction_distance
	force_raycast_update()
	var collider := get_collider() as CollisionObject3D
	if collider == null or collider.is_queued_for_deletion():
		return null

	var interactable := collider.get_node_or_null(^"Interactable") as Interactable
	if interactable == null or not interactable.enabled or interactable.is_queued_for_deletion():
		return null
	return interactable


func _set_target(target: Interactable) -> void:
	_target = target
	var label := target.interaction_label if target != null else ""
	if label != _prompt_label:
		_prompt_label = label
		prompt_changed.emit(label)
