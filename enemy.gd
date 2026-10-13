extends CharacterBody3D

class_name Enemy

const TOO_SMALL_FLOAT := 0.0001

@export var vision_detector: Area3D

@export var max_speed: float = 50.0
@export var acceleration: float = 5.0

@export var max_steering_acceleration: float = 30.0

@export var separation_range: float = 6.0
@export var separation_strength: float = 9.0
@export var max_separation_acceleration: float = 20.0

@export var alignment_strength: float = 2.0
@export var max_alignment_acceleration: float = 5

@export var cohesion_strength: float = 4.0
@export var max_cohesion_acceleration: float = 10.0

var tracked_enemies: Dictionary[Enemy, bool] = {}

func _ready() -> void:
  motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

func _physics_process(_delta: float) -> void:
  var forward_acceleration := global_transform.basis * Vector3.FORWARD * acceleration
  var steering_acceleration := (
    _calculate_separation_acceleration()
    + _calculate_alignment_acceleration()
    + _calculate_cohesion_acceleration()
  ).limit_length(max_steering_acceleration)

  velocity += (forward_acceleration + steering_acceleration) * _delta
  velocity = velocity.limit_length(max_speed)

  if velocity.length_squared() > TOO_SMALL_FLOAT:
    look_at(global_position + velocity)

  move_and_slide()

  velocity = get_real_velocity()

  if velocity.length_squared() > TOO_SMALL_FLOAT:
    look_at(global_position + velocity)


func _on_vision_detector_body_entered(body: Node3D) -> void:
  var enemy := body as Enemy
  if enemy == null or enemy == self: return

  tracked_enemies[enemy] = true


func _on_vision_detector_body_exited(body: Node3D) -> void:
  var enemy := body as Enemy
  if enemy == null or enemy == self: return

  tracked_enemies.erase(body)

func _calculate_separation_acceleration() -> Vector3:
  if tracked_enemies.size() == 0: return Vector3.ZERO

  var result := Vector3.ZERO

  for enemy in tracked_enemies:
    var position_delta := global_position - enemy.global_position
    var position_delta_squared := position_delta.length_squared()

    if position_delta_squared > separation_range ** 2 or position_delta_squared < TOO_SMALL_FLOAT: continue

    result += position_delta.normalized() / position_delta_squared # Inverse Square

  result = (result * separation_strength).limit_length(max_separation_acceleration)

  return result

func _calculate_alignment_acceleration() -> Vector3:
  if tracked_enemies.size() == 0: return Vector3.ZERO

  var velocity_sum := Vector3.ZERO

  for enemy in tracked_enemies:
    velocity_sum += enemy.get_real_velocity()

  var average_velocity := velocity_sum / tracked_enemies.size()

  return ((average_velocity - velocity) * alignment_strength).limit_length(max_alignment_acceleration)

func _calculate_cohesion_acceleration() -> Vector3:
  if tracked_enemies.size() == 0: return Vector3.ZERO

  var position_sum := Vector3.ZERO

  for enemy in tracked_enemies:
    position_sum += enemy.global_position
  
  var position_average := position_sum / tracked_enemies.size()

  return ((position_average - global_position) * cohesion_strength).limit_length(max_cohesion_acceleration)

