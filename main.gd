extends Node3D

@export var swarm_position1: Marker3D
@export var swarm_position2: Marker3D

@export var swarm: Swarm

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("position1"):
		_set_swarm_position(swarm_position1)

	if event.is_action_pressed("position2"):
		_set_swarm_position(swarm_position2)

func _set_swarm_position(marker: Marker3D):
	swarm.target = marker

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
