class_name LightMote
extends Node2D

const TARGET_OFFSET: Vector2 = Vector2(0.0, -8.0)
const ABSORB_DISTANCE: float = 4.0

@export var burst_speed: float = 110.0
@export var drag: float = 220.0
@export var homing_acceleration: float = 450.0

var _target: Node2D
var _player: Player
var _light: float = 0.0
var _velocity: Vector2 = Vector2.ZERO
var _homing_speed: float = 0.0


func launch(start: Vector2, target: Node2D, player: Player, light: float) -> void:
	position = start
	_target = target
	_player = player
	_light = light
	_velocity = Vector2.from_angle(randf() * TAU) * randf_range(0.5, 1.0) * burst_speed
	
	
func _process(delta: float) -> void:
	if not is_instance_valid(_target):
		_target = _player
	
	_velocity = _velocity.move_toward(Vector2.ZERO, drag * delta)
	_homing_speed += homing_acceleration * delta
	
	var goal: Vector2 = _target.global_position + TARGET_OFFSET
	global_position += _velocity * delta
	global_position = global_position.move_toward(goal, _homing_speed * delta)
	
	if global_position.distance_to(goal) < ABSORB_DISTANCE:
		_target.absorb_light(_light)
		queue_free()
		
		
func _draw() -> void:
	draw_circle(Vector2.ZERO, 1.5, Color.LIGHT_YELLOW)
