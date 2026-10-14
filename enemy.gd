extends CharacterBody3D

class_name Enemy

const TOO_SMALL_FLOAT := 0.001

@export var vision_detector: Area3D

@export var desired_speed: float = 25
@export var max_speed: float = 50
@export var acceleration: float = 10

@export var max_steering_acceleration: float = 1000

@export var separation_range: float = 6.0
@export var separation_strength: float = 7.0
@export var max_separation_acceleration: float = 100

@export var alignment_response_time: float = 4.5
@export var max_alignment_acceleration: float = 50

@export var cohesion_strength: float = 1.5
@export var max_cohesion_acceleration: float = 50.0

@export var target_acceleration_time: float = 1.8
@export var max_target_acceleration: float = 40

@export var containment_radius: float = 30
@export var containment_strength: float = 3
@export var max_containment_acceleration: float = 20

var was_shot := false
var shot_impact_direction := Vector3.ZERO
@export var shot_reaction_velocity: float = 35

var has_target: bool = false
var target: Vector3 = Vector3.ZERO # global space

var tracked_enemies: Dictionary[Enemy, bool] = {}

func _ready() -> void:
  motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

func _physics_process(_delta: float) -> void:
  var forward_acceleration := global_transform.basis * Vector3.FORWARD * acceleration
  var steering_acceleration := (
    _calculate_separation_acceleration()
    + _calculate_alignment_acceleration()
    + _calculate_cohesion_acceleration()
    + _calculate_target_acceleration()
    + _calculate_containment_acceleration()
  ).limit_length(max_steering_acceleration)

  velocity += (forward_acceleration + steering_acceleration) * _delta
  velocity = velocity.limit_length(max_speed)

  if was_shot:
    was_shot = false
    velocity += shot_impact_direction * shot_reaction_velocity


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
  var velocity_delta = average_velocity - velocity

  return ((velocity_delta / maxf(alignment_response_time, TOO_SMALL_FLOAT))).limit_length(max_alignment_acceleration)

func _calculate_cohesion_acceleration() -> Vector3:
  if tracked_enemies.size() == 0: return Vector3.ZERO

  var position_sum := Vector3.ZERO

  for enemy in tracked_enemies:
    position_sum += enemy.global_position
  
  var position_average := position_sum / tracked_enemies.size()

  return ((position_average - global_position) * cohesion_strength).limit_length(max_cohesion_acceleration)

func set_target(new_target: Vector3) -> void:
  target = new_target
  has_target = true

func clear_target() -> void:
  target = Vector3.ZERO
  has_target = false

func _calculate_target_acceleration() -> Vector3:
  if not has_target: return Vector3.ZERO

  var vector_to_target := global_position.direction_to(target)
  var desired_velocity := vector_to_target * desired_speed
  var velocity_delta := desired_velocity - velocity

  return ((velocity_delta / maxf(target_acceleration_time, TOO_SMALL_FLOAT))).limit_length(max_target_acceleration)

func _calculate_containment_acceleration() -> Vector3:
    if not has_target: return Vector3.ZERO

    var offset := target - global_position
    var distance := offset.length()

    if distance <= containment_radius:
        return Vector3.ZERO

    var excess_distance := distance - containment_radius

    return ((offset / distance) * excess_distance * containment_strength).limit_length(max_containment_acceleration)

func handle_shot(in_shot_impact_direction: Vector3) -> void:
  print("Ah you shot me!", name)
  was_shot = true
  shot_impact_direction = in_shot_impact_direction
