class_name Projectile
extends Area2D

signal shattered(at: Vector2, light: float)

const EMBER_OFFSET: float = 6.0

@export var speed: float = 160.0
@export var burst_scene: PackedScene

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D 

var _direction: Vector2 = Vector2.ZERO
var _travelled: float = 0.0
var _max_range: float = 0.0
var _damage: int = 0
var _ember_light: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_sprite.rotation = _direction.angle()
	_sprite.animation_finished.connect(_sprite.play.bind("fly"))
	
	
func _physics_process(delta: float) -> void:
	var step: float = speed * delta
	position += _direction * step
	_travelled += step

	if _travelled >= _max_range:
		_shatter()


func launch(start: Vector2, direction: Vector2, damage: int, max_range: float, ember_light: float) -> void:
	position = start
	_direction = direction
	_damage = damage
	_max_range = max_range
	_ember_light = ember_light
	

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
		
	var burst: Burst = burst_scene.instantiate()
	burst.position = position + _sprite.position
	get_parent().add_child(burst)
	shattered.emit(position - _direction * EMBER_OFFSET, _ember_light)
	queue_free()
