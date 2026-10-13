extends Node3D

class_name Swarm

@export var target: Marker3D:
	set(new_target):
		target = new_target
		_set_target_for_sentinels()

var sentinels: Array[Enemy] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child is Enemy:
			sentinels.push_back(child)

	_set_target_for_sentinels()

func _set_target_for_sentinels():
	for sentinel in sentinels:
		sentinel.set_target(target.global_position)

func _clear_target_for_sentinels():
	for sentinel in sentinels:
		sentinel.clear_target()
