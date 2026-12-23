class_name Player
extends CharacterBody2D

signal projectile_fired(projectile: Projectile)
signal died
signal damaged

const BLINK_INTERVAL: float = 0.1
const SHOT_KICK: float = -0.08
const EMPTY_KICK: float = -0.05
const ABSORB_KICK: float = 0.04

@export var max_speed: float = 90.0
@export var acceleration: float = 600.0
@export var friction: float = 450.0
@export var projectile_scene: PackedScene
@export var shots_per_second: float = 2.5
@export var invincibility_duration: float = 1.0
@export var knockback_strength: float = 160.0
@export var light_per_shot: float = 12.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health: Health = $Health
@onready var _light: PlayerLight = $PointLight2D
@onready var _light_reserve: LightReserve = $LightReserve

var _shoot_cooldown: float = 0.0
var _invincibility_left: float = 0.0


func _ready() -> void:
	_health.died.connect(died.emit)
	
	
func get_health() -> Health:
	return _health
	
	
func get_light() -> PlayerLight:
	return _light
	
	
func absorb_light(amount: float) -> void:
	_light_reserve.restore(amount)
	_light.kick(ABSORB_KICK)
	
	
func refill_light() -> void:
	_light_reserve.refill()
	
	
func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var rate: float = friction if direction.is_zero_approx() else acceleration
	
	velocity = velocity.move_toward(direction * max_speed, rate * delta)
	move_and_slide()
	
	_update_animation(direction)
	_update_shooting(delta)
	_update_invincibility(delta)
	_light.update_light(_light_reserve.get_ratio(), delta)
	
	
func take_damage(amount: int, hit_direction: Vector2) -> void:
	if _invincibility_left > 0.0:
		return
		
	_invincibility_left = invincibility_duration
	velocity = hit_direction * knockback_strength
	damaged.emit()
	_health.take_damage(amount)
	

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
	if not _light_reserve.try_spend(light_per_shot):
		_light.kick(EMPTY_KICK)
		return
		
	_light.kick(SHOT_KICK)
	
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.launch(global_position, direction)
	projectile_fired.emit(projectile)
	
	
func _update_invincibility(delta: float) -> void:
	_invincibility_left = maxf(_invincibility_left - delta, 0.0)
	
	var is_faded: bool = fmod(_invincibility_left, BLINK_INTERVAL * 2.0) > BLINK_INTERVAL
	_sprite.modulate.a = 0.3 if is_faded else 1.0
	
	
func _get_shoot_direction() -> Vector2:
	var input: Vector2 = Input.get_vector("shoot_left", "shoot_right", "shoot_up", "shoot_down")
	
	if absf(input.x) >= absf(input.y):
		return Vector2(signf(input.x), 0.0)
	return Vector2(0.0, signf(input.y))
