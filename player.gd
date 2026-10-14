extends CharacterBody3D

const RAY_LENGTH = 1000

@export var head: Node3D
@export var camera: Camera3D

@export var mouse_sensitivity: float = 0.002


const SPEED: float = 5.0
const JUMP_VELOCITY: float = 4.5

var shot_requested = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(_delta: float) -> void:
	_handle_shot()

func _handle_shot():
	if not shot_requested: return

	shot_requested = false

	var space_state := get_world_3d().direct_space_state

	var ray_origin := camera.global_position
	var ray_direction := -camera.global_transform.basis.z
	var ray_end := camera.global_position + ray_direction * RAY_LENGTH

	var ray_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	ray_query.collide_with_bodies = true

	var result := space_state.intersect_ray(ray_query)

	if result:
			var collider: Object = result["collider"]
			if collider.has_method("handle_shot"):
					collider.call("handle_shot", ray_direction)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	if event is InputEventMouseMotion:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return

		rotate_y(-event.screen_relative.x * mouse_sensitivity)
		head.rotate_x(-event.screen_relative.y * mouse_sensitivity)

		head.rotation.x = clampf(
			head.rotation.x,
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)
		return

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return

	if event.is_action_pressed("shoot"):
		print("Bang")
		shot_requested = true
		return
