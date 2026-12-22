class_name Projectile
extends Area2D

@export var speed: float = 160.0
@export var max_range: float = 120.0
@export var spin_speed: float = 360.0
@export var damage: int = 1

@onready var _sprite: Sprite2D = $Sprite2D 

var _direction: Vector2 = Vector2.ZERO
var _travelled: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	
func _physics_process(delta: float) -> void:
	var step: float = speed * delta
	position += _direction * step
	_travelled += step

	_sprite.rotation_degrees += spin_speed * delta
	
	if _travelled >= max_range:
		queue_free()


func launch(start: Vector2, direction: Vector2) -> void:
	position = start
	_direction = direction
	

func _on_body_entered(body: Node2D) -> void:
	var enemy: Enemy = body as Enemy
	if enemy != null:
		enemy.take_damage(damage, _direction)
	
	queue_free()
