class_name Player
extends CharacterBody2D

signal projectile_fired(projectile: Projectile)
signal died
signal damaged

const BLINK_INTERVAL: float = 0.1
const LIT_RADIUS_FACTOR: float = 0.75
const SHOT_KICK: float = -0.08
const EMPTY_KICK: float = -0.05
const ABSORB_KICK: float = 0.04
const LOW_LIGHT_RATIO: float = 0.35
const FLICKER_STRENGTH: float = 0.04

@export var max_speed: float = 90.0
@export var acceleration: float = 600.0
@export var friction: float = 450.0
@export var projectile_scene: PackedScene
@export var shots_per_second: float = 2.5
@export var invincibility_duration: float = 1.0
@export var knockback_strength: float = 160.0
@export var light_per_shot: float = 12.0
@export var min_light_scale: float = 0.18
@export var max_light_scale: float = 0.6
@export var light_smoothing: float = 10.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health: Health = $Health
@onready var _light: PointLight2D = $PointLight2D
@onready var _light_reserve: LightReserve = $LightReserve

var _shoot_cooldown: float = 0.0
var _invincibility_left: float = 0.0
var _light_scale: float = 0.0
var _light_kick: float = 0.0


func _ready() -> void:
	_health.died.connect(died.emit)
	
	
func get_health() -> Health:
	return _health
	
	
func absorb_light(amount: float) -> void:
	_light_reserve.restore(amount)
	_light_kick += ABSORB_KICK
	
	
func refill_light() -> void:
	_light_reserve.refill()
	
	
func is_illuminating(point: Vector2) -> bool:
	var radius: float = _light.texture.get_width() / 2.0 * _light_scale
	return _light.global_position.distance_to(point) <= radius * LIT_RADIUS_FACTOR
	
	
func get_light_strength(point: Vector2) -> float:
	var radius: float = _light.texture.get_width() / 2.0 * _light.texture_scale
	return clampf(1.0 - _light.global_position.distance_to(point) / radius, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var rate: float = friction if direction.is_zero_approx() else acceleration
	
	velocity = velocity.move_toward(direction * max_speed, rate * delta)
	move_and_slide()
	
	_update_animation(direction)
	_update_shooting(delta)
	_update_invincibility(delta)
	_update_light(delta)
	
	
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
		_light_kick = EMPTY_KICK
		return
		
	_light_kick = SHOT_KICK
	
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.launch(global_position, direction)
	projectile_fired.emit(projectile)
	
	
func _update_invincibility(delta: float) -> void:
	_invincibility_left = maxf(_invincibility_left - delta, 0.0)
	
	var is_faded: bool = fmod(_invincibility_left, BLINK_INTERVAL * 2.0) > BLINK_INTERVAL
	_sprite.modulate.a = 0.3 if is_faded else 1.0
	
	
func _update_light(delta: float) -> void:
	var ratio: float = _light_reserve.get_ratio()
	var weight: float = 1.0 - exp(-light_smoothing * delta)
	
	_light_scale = lerpf(_light_scale, lerpf(min_light_scale, max_light_scale, ratio), weight)
	_light_kick = lerpf(_light_kick, 0.0, weight)
	
	var time: float = Time.get_ticks_msec() / 1000.0
	var flicker: float = sin(time * 23.0) * sin(time * 37.0) * FLICKER_STRENGTH
	flicker *= clampf(1.0 - ratio / LOW_LIGHT_RATIO, 0.0, 1.0)
	
	_light.texture_scale = maxf(_light_scale + _light_kick + flicker, 0.05)
	
	
func _get_shoot_direction() -> Vector2:
	var input: Vector2 = Input.get_vector("shoot_left", "shoot_right", "shoot_up", "shoot_down")
	
	if absf(input.x) >= absf(input.y):
		return Vector2(signf(input.x), 0.0)
	return Vector2(0.0, signf(input.y))
