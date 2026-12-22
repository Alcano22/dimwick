class_name Enemy
extends CharacterBody2D

const FLASH_COLOR: Color = Color(4.0, 4.0, 4.0)
const FLASH_DURATION: float = 0.15

@export var move_speed: float = 45.0
@export var acceleration: float = 400.0
@export var knockback_strength: float = 120.0

var _target: Player

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health: Health = $Health


func _ready() -> void:
	_target = get_tree().get_first_node_in_group("player")
	_health.died.connect(queue_free)
	
	
func _physics_process(delta: float) -> void:
	var direction: Vector2 = _get_move_direction()
	
	velocity = velocity.move_toward(direction * move_speed, acceleration * delta)
	move_and_slide()
	
	_update_animation(direction)
	
	
func take_damage(amount: int, hit_direction: Vector2) -> void:
	velocity = hit_direction * knockback_strength
	_flash()
	_health.take_damage(amount)
	

func _get_move_direction() -> Vector2:
	return Vector2.ZERO
	
	
func _update_animation(direction: Vector2) -> void:
	_sprite.play("idle" if direction.is_zero_approx() else "run")
	
	if direction.x != 0.0:
		_sprite.flip_h = direction.x < 0.0
		
		
func _flash() -> void:
	_sprite.modulate = FLASH_COLOR
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, FLASH_DURATION)
