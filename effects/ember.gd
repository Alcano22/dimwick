class_name Ember
extends Node2D

const TARGET_OFFSET: Vector2 = Vector2(0.0, -8.0)
const COLLECT_DISTANCE: float = 4.0
const BOUNCE_MASK: int = 0b100001

@export var burn_duration: float = 4.0
@export var attract_radius: float = 20.0
@export var attract_acceleration: float = 500.0
@export var min_scatter_speed: float = 140.0
@export var max_scatter_speed: float = 170.0
@export var scatter_drag: float = 300.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _trail: CPUParticles2D = $Trail
@onready var _hitbox: Area2D = $Hitbox

var _player: Player
var _light: float = 0.0
var _speed: float = 0.0
var _is_attracted: bool = false
var _velocity: Vector2 = Vector2.ZERO
var _damage: int = 0


func _ready() -> void:
	_sprite.animation_finished.connect(queue_free)
	_hitbox.monitoring = _damage > 0
	
	
func launch(start: Vector2, player: Player, light: float) -> void:
	position = start
	_player = player
	_light = light
	_velocity = Vector2.from_angle(randf() * TAU) * randf_range(min_scatter_speed, max_scatter_speed)
	_damage = roundi(player.get_stat(StatModifier.Stat.EMBER_DAMAGE))
	
	
func _physics_process(delta: float) -> void:
	if _velocity.is_zero_approx():
		if _damage > 0 and not _is_attracted:
			_burn_enemy()
		return
		
	_velocity = _velocity.move_toward(Vector2.ZERO, scatter_drag * delta)
	var motion: Vector2 = _velocity * delta
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		global_position, global_position + motion, BOUNCE_MASK
	)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	
	if hit.is_empty():
		global_position += motion
	else:
		var normal: Vector2 = hit["normal"]
		_velocity = _velocity.bounce(normal)
		
		
func _burn_enemy() -> void:
	for body: Node2D in _hitbox.get_overlapping_bodies():
		var enemy: Enemy = body as Enemy
		if enemy != null:
			enemy.take_damage(_damage, global_position.direction_to(enemy.global_position))
			queue_free()
			return
	
	
func _process(delta: float) -> void:
	if not _velocity.is_zero_approx():
		return
	
	if _is_attracted:
		_fly_to_player(delta)
		return
		
	burn_duration -= delta
	if burn_duration <= 0.0:
		_sprite.play("fade")
		
	if global_position.distance_to(_player.global_position) < attract_radius:
		_start_flying()
		
		
func _start_flying() -> void:
	_is_attracted = true
	_sprite.play("fly")
	_trail.emitting = true
	
	
func _fly_to_player(delta: float) -> void:
	var goal: Vector2 = _player.global_position + TARGET_OFFSET
	_speed += attract_acceleration * delta
	global_position = global_position.move_toward(goal, _speed * delta)
	
	if global_position.distance_to(goal) < COLLECT_DISTANCE:
		_player.absorb_light(_light)
		queue_free()
