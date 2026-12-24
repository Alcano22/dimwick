class_name Projectile
extends Area2D

signal shattered(at: Vector2, light: float)

const EMBER_OFFSET: float = 6.0
const WALL_MARGIN: float = 3.0
const MIRROR_ANGLE: float = PI / 4.0

@export var speed: float = 160.0
@export var burst_scene: PackedScene
@export_flags_2d_physics var wall_mask: int = 33

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D 

var _direction: Vector2 = Vector2.ZERO
var _travelled: float = 0.0
var _max_range: float = 0.0
var _damage: int = 0
var _ember_light: float = 0.0
var _bounces_left: int = 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_sprite.rotation = _direction.angle()
	_sprite.animation_finished.connect(_sprite.play.bind("fly"))
	
	
func _physics_process(delta: float) -> void:
	var step: float = speed * delta
	
	if _bounces_left > 0:
		var normal: Vector2 = _find_wall_normal(step + WALL_MARGIN)
		if not normal.is_zero_approx():
			_bounce(normal)
			return
	
	position += _direction * step
	_travelled += step

	if _travelled >= _max_range:
		_shatter()


func launch(start: Vector2, direction: Vector2, damage: int, max_range: float, 
			ember_light: float, bounces: int) -> void:
	position = start
	_direction = direction
	_damage = damage
	_max_range = max_range
	_ember_light = ember_light
	_bounces_left = bounces
	

func _on_body_entered(body: Node2D) -> void:
	var enemy: Enemy = body as Enemy
	if enemy != null:
		enemy.take_damage(_damage, _direction)
		
	var candle: Candle = body as Candle
	if candle != null:
		candle.ignite()
	
	_shatter()


func _shatter() -> void:
	if is_queued_for_deletion():
		return
		
	_spawn_burst()
	shattered.emit(position - _direction * EMBER_OFFSET, _ember_light)
	queue_free()
	
	
func _find_wall_normal(distance: float) -> Vector2:
	var target: Vector2 = global_position + _direction * distance
	var query := PhysicsRayQueryParameters2D.create(global_position, target, wall_mask)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	
	if hit.is_empty() or hit.collider is Candle:
		return Vector2.ZERO
	return hit.normal
	
	
func _bounce(normal: Vector2) -> void:
	var is_head_on: bool = _direction.dot(normal) < -0.99
	
	_bounces_left -= 1
	_travelled = 0.0
	_direction = _direction.bounce(normal)
	if is_head_on:
		_direction = _direction.rotated(MIRROR_ANGLE)
		
	_sprite.rotation = _direction.angle()
	_spawn_burst()
	
	
func _spawn_burst() -> void:
	var burst: Burst = burst_scene.instantiate()
	burst.position = position + _sprite.position
	get_parent().add_child(burst)
