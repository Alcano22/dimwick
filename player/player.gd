class_name Player
extends CharacterBody2D

signal projectile_fired(projectile: Projectile)
signal died
signal damaged
signal item_picked_up(item: Item)

const BLINK_INTERVAL: float = 0.1
const SHOT_KICK: float = -0.08
const EMPTY_KICK: float = -0.05
const ABSORB_KICK: float = 0.04

@export var acceleration: float = 600.0
@export var friction: float = 450.0
@export var projectile_scene: PackedScene
@export var invincibility_duration: float = 1.0
@export var knockback_strength: float = 160.0
@export var ember_share: float = 0.5

@onready var _sprite: CharacterSprite = $AnimatedSprite2D
@onready var _health: Health = $Health
@onready var _light: PlayerLight = $PointLight2D
@onready var _light_reserve: LightReserve = $LightReserve
@onready var _stats: PlayerStats = $PlayerStats
@onready var _shot_sound: AudioStreamPlayer = $ShotSound
@onready var _collect_sound: AudioStreamPlayer = $CollectSound
@onready var _listener: AudioListener2D = $AudioListener2D

var _shoot_cooldown: float = 0.0
var _invincibility_left: float = 0.0


func _ready() -> void:
	_health.died.connect(died.emit)
	_stats.changed.connect(_apply_light_stats)
	_apply_light_stats()
	_listener.make_current()
	
	
func pick_up(item: Item) -> void:
	_stats.add_item(item)
	item_picked_up.emit(item)
	
	
func _apply_light_stats() -> void:
	_light_reserve.configure(
		_stats.get_value(StatModifier.Stat.MAX_LIGHT),
		_stats.get_value(StatModifier.Stat.LIGHT_RECHARGE)
	)
	
	
func get_health() -> Health:
	return _health
	
	
func get_light() -> PlayerLight:
	return _light
	
	
func get_stat(stat: StatModifier.Stat) -> float:
	return _stats.get_value(stat)
	
	
func absorb_light(amount: float) -> void:
	_light_reserve.restore(amount)
	_light.kick(ABSORB_KICK)
	_collect_sound.play()
	
	
func refill_light() -> void:
	_light_reserve.refill()
	
	
func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var rate: float = friction if direction.is_zero_approx() else acceleration
	
	velocity = velocity.move_toward(direction * _stats.get_value(StatModifier.Stat.SPEED), rate * delta)
	move_and_slide()
	
	_sprite.update_movement(direction)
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
	
func _update_shooting(delta: float) -> void:
	_shoot_cooldown = maxf(_shoot_cooldown - delta, 0.0)
	
	var direction: Vector2 = _get_shoot_direction()
	if direction.is_zero_approx() or _shoot_cooldown > 0.0:
		return
		
	_shoot_cooldown = 1.0 / _stats.get_value(StatModifier.Stat.FIRE_RATE)
	var cost: float = _stats.get_value(StatModifier.Stat.SHOT_COST)
	if not _light_reserve.try_spend(cost):
		_light.kick(EMPTY_KICK)
		return
		
	_light.kick(SHOT_KICK)
	_shot_sound.play()
	
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.launch(
		global_position,
		direction,
		roundi(_stats.get_value(StatModifier.Stat.DAMAGE)),
		_stats.get_value(StatModifier.Stat.RANGE),
		cost * ember_share,
		roundi(_stats.get_value(StatModifier.Stat.BOUNCES))
	)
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
