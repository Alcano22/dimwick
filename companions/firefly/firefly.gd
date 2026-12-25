class_name Firefly
extends Node2D

const GROUP: StringName = &"fireflies"
const PLAYER_HEIGHT: float = 24.0
const HOVER_GAP: float = 7.0
const ORBIT_RADIUS: float = 14.0
const ORBIT_SPEED: float = 2.0
const SWAY_SIZE: Vector2 = Vector2(4.0, 2.0)
const SWAY_SPEED: float = 5.0
const APPROACH_FACTOR: float = 6.0
const MIN_FLIP_SPEED: float = 15.0
const CATCH_UP_DISTANCE: float = 200.0

@export var max_speed: float = 130.0
@export var agility: float = 6.0

@onready var _body: Node2D = $Body
@onready var _sprite: AnimatedSprite2D = $Body/AnimatedSprite2D

var _player: Player
var _target: Enemy
var _velocity: Vector2 = Vector2.ZERO
var _time: float = 0.0


func _ready() -> void:
	add_to_group(GROUP)
	_player = get_tree().get_first_node_in_group("player")
	
	_time = randf() * 10.0
	
	
func _process(delta: float) -> void:
	_time += delta
	if not is_instance_valid(_target):
		_target = _find_target()
		
	if _target != null:
		_fly_to(_target.global_position, _target.get_height() + HOVER_GAP, delta)
	else:
		_follow_player(delta)
		
		
func is_lighting(enemy: Enemy) -> bool:
	return _target == enemy
	
	
func _follow_player(delta: float) -> void:
	if global_position.distance_to(_player.global_position) > CATCH_UP_DISTANCE:
		global_position = _player.global_position
		
	var orbit: Vector2 = Vector2.from_angle(_time * ORBIT_SPEED) * ORBIT_RADIUS
	_fly_to(_player.global_position + orbit, PLAYER_HEIGHT, delta)
	
	
func _fly_to(ground_point: Vector2, height: float, delta: float) -> void:
	var weight: float = 1.0 - exp(-agility * delta)
	var sway: Vector2 = Vector2(sin(_time * SWAY_SPEED), sin(_time * SWAY_SPEED * 1.7)) * SWAY_SIZE
	
	var wanted: Vector2 = (ground_point - global_position) * APPROACH_FACTOR
	_velocity = _velocity.lerp(wanted.limit_length(max_speed), weight)
	global_position += _velocity * delta
	
	_body.position.x = sway.x
	_body.position.y = lerpf(_body.position.y, sway.y - height, weight)
	
	if absf(_velocity.x) > MIN_FLIP_SPEED:
		_sprite.flip_h = _velocity.x < 0.0
		
		
func _find_target() -> Enemy:
	var closest: Enemy = null
	var closest_distance: float = INF
	for enemy: Enemy in get_tree().get_nodes_in_group(Enemy.GROUP):
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance < closest_distance and _is_valid_target(enemy):
			closest = enemy
			closest_distance = distance
	return closest
	
	
func _is_valid_target(enemy: Enemy) -> bool:
	if enemy.is_queued_for_deletion() or not enemy.can_process():
		return false
	return enemy.is_weakened_by_light() and not _is_taken(enemy)
	
	
func _is_taken(enemy: Enemy) -> bool:
	for firefly: Firefly in get_tree().get_nodes_in_group(GROUP):
		if firefly.is_lighting(enemy):
			return true
	return false
