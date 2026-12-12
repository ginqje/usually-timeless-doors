class_name EnvironmentRecovery
extends Node3D

signal hold_changed(progress: float)
signal fade_changed(opacity: float)
signal recovered(reason: String)

const PLAYER := preload("res://scenes/shared/player/player.gd")
const RECOVER_ACTION := &"recover"

@export var player: PLAYER
@export var safe_points: Array[Marker3D] = []
@export var use_vertical_bounds := true
@export var vertical_bounds := Vector2(-30.0, 1000.0)
@export var recover_from_prolonged_fall := true
@export_range(0.1, 30.0, 0.1, "or_greater", "suffix:s") var fall_seconds := 3.0
@export_range(0.1, 10.0, 0.1, "or_greater", "suffix:s") var hold_seconds := 2.0
@export_range(0.1, 2.0, 0.05, "or_greater", "suffix:s") var fade_seconds := 0.5

var _hold_elapsed := 0.0
var _manual_armed := false
var _automatic_armed := true
var _fall_elapsed := 0.0
var _reason := ""
var _fade_elapsed := 0.0


func _ready() -> void:
	# Detect falls and lock gameplay before the player and its interaction ray run.
	process_physics_priority = -1
	get_window().focus_exited.connect(_cancel_manual_hold)


func _exit_tree() -> void:
	if is_recovering() and is_instance_valid(player) and player.is_node_ready():
		player.set_recovery_locked(false)


func set_narrative_suspended(suspended: bool) -> void:
	set_physics_process(not suspended)
	if not suspended:
		return
	_cancel_manual_hold()
	_fall_elapsed = 0.0
	_automatic_armed = true
	if is_recovering():
		_reason = ""
		player.set_recovery_locked(false)
		fade_changed.emit(0.0)


func is_recovering() -> bool:
	return not _reason.is_empty()


func _input(event: InputEvent) -> void:
	if event.is_action_released(RECOVER_ACTION):
		_clear_hold()


func _cancel_manual_hold() -> void:
	_manual_armed = false
	_clear_hold()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.get_world_3d() != get_world_3d():
		return
	var held := Input.is_action_pressed(RECOVER_ACTION)
	if is_recovering():
		_advance_fade(delta)
		return

	var outside := _outside_bounds(player.global_position)
	var grounded := player.is_on_floor()
	if grounded and not outside:
		_automatic_armed = true
	var falling := not grounded and player.velocity.y < -0.01
	_fall_elapsed = _fall_elapsed + delta if recover_from_prolonged_fall and falling else 0.0
	if _automatic_armed and (outside or _fall_elapsed >= fall_seconds):
		_automatic_armed = false
		if _begin_recovery("Outside safe bounds" if outside else "Prolonged fall"):
			return
	_update_manual_hold(delta, held, player.is_gameplay_input_available())


func _update_manual_hold(delta: float, held: bool, available: bool) -> void:
	if not held or not available:
		_manual_armed = not held
		_clear_hold()
		return
	if not _manual_armed:
		return
	_hold_elapsed += delta
	hold_changed.emit(clampf(_hold_elapsed / hold_seconds, 0.0, 1.0))
	if _hold_elapsed + 0.00001 >= hold_seconds:
		_manual_armed = false
		_clear_hold()
		_begin_recovery("Manual recovery")


func _clear_hold() -> void:
	if _hold_elapsed > 0.0:
		_hold_elapsed = 0.0
		hold_changed.emit(0.0)


func _begin_recovery(reason: String) -> bool:
	if _find_safe_point() == null:
		push_warning("%s has no usable recovery marker." % get_path())
		return false
	_reason = reason
	_fade_elapsed = 0.0
	_manual_armed = false
	_clear_hold()
	player.set_recovery_locked(true)
	return true


func _advance_fade(delta: float) -> void:
	var duration := maxf(fade_seconds, 0.1)
	var midpoint := duration * 0.5
	var previous := _fade_elapsed
	_fade_elapsed += delta
	if previous < midpoint and _fade_elapsed >= midpoint:
		# Recheck after fade-in in case geometry or the environment changed.
		var destination := _find_safe_point()
		if destination != null:
			player.restore_recovery_pose(_marker_pose(destination))
			recovered.emit(_reason)
		else:
			push_warning("%s lost its safe recovery markers during the fade." % get_path())
		_fall_elapsed = 0.0
		_automatic_armed = false
		fade_changed.emit(1.0)
		return

	var phase := clampf(_fade_elapsed / duration, 0.0, 1.0)
	fade_changed.emit(smoothstep(0.0, 1.0, 1.0 - absf(phase * 2.0 - 1.0)))
	if phase >= 1.0:
		_reason = ""
		player.set_recovery_locked(false)


func _outside_bounds(point: Vector3) -> bool:
	var height := to_local(point).y
	return use_vertical_bounds and (height < vertical_bounds.x or height > vertical_bounds.y)


func _find_safe_point() -> Marker3D:
	for marker in safe_points:
		if not is_instance_valid(marker) or not is_ancestor_of(marker) or marker.is_queued_for_deletion():
			continue
		var pose := _marker_pose(marker)
		if pose.is_finite() and not _outside_bounds(pose.origin) and player.recovery_pose_is_clear(pose):
			return marker
	return null


func _marker_pose(marker: Marker3D) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, marker.global_rotation.y), marker.global_position)
