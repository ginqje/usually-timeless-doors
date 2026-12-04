class_name Interactable
extends Node

signal interacted

@export var enabled := true
@export var interaction_label := "Interact"


func interact() -> void:
	if enabled:
		interacted.emit()
