class_name Player
extends CharacterBody2D
signal projectile_fired(projectile: Projectile)

@export var max_speed: float = 90.0
@export var acceleration: float = 600.0
@export var friction: float = 450.0
@export var projectile_scene: PackedScene
@export var shots_per_second: float = 2.5

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
var _shoot_cooldown: float = 0.0


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var rate: float = friction if direction.is_zero_approx() else acceleration
	
	velocity = velocity.move_toward(direction * max_speed, rate * delta)
	move_and_slide()
	
	_update_animation(direction)
	_update_shooting(delta)
	

func _update_animation(direction: Vector2) -> void:
	_sprite.play("idle" if direction.is_zero_approx() else "run")
	
	if direction.x != 0.0:
		_sprite.flip_h = direction.x < 0.0
		
		
func _update_shooting(delta: float) -> void:
	_shoot_cooldown = maxf(_shoot_cooldown - delta, 0.0)
	
	var direction: Vector2 = _get_shoot_direction()
	if direction.is_zero_approx() or _shoot_cooldown > 0.0:
		return
		
	_shoot_cooldown = 1.0 / shots_per_second
	
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.launch(global_position, direction)
	projectile_fired.emit(projectile)
	
	
func _get_shoot_direction() -> Vector2:
	var input: Vector2 = Input.get_vector("shoot_left", "shoot_right", "shoot_up", "shoot_down")
	
	if absf(input.x) >= absf(input.y):
		return Vector2(signf(input.x), 0.0)
	return Vector2(0.0, signf(input.y))
