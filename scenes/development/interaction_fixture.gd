extends StaticBody3D

@export var fixture_label := "COLOR"
@export var interaction_label := "Change color"
@export var starts_enabled := true
@export var show_toggle_state := false

var _active := false
var _material := StandardMaterial3D.new()

@onready var _interactable: Interactable = $Interactable
@onready var _label: Label3D = $Label3D
@onready var _mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	_interactable.enabled = starts_enabled
	_interactable.interaction_label = interaction_label
	_interactable.interacted.connect(_toggle)
	_mesh.material_override = _material
	_refresh()


func _toggle() -> void:
	_active = not _active
	_refresh()


func _refresh() -> void:
	_material.albedo_color = Color(0.22, 0.74, 0.58) if _active else Color(0.76, 0.44, 0.21)
	_label.text = fixture_label
	if show_toggle_state:
		_label.text += ": ON" if _active else ": OFF"
