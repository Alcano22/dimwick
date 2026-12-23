class_name Enemy
extends CharacterBody2D

signal died

const FLASH_COLOR: Color = Color(4.0, 4.0, 4.0)
const FLASH_DURATION: float = 0.15
const EYE_FADE_END: float = 0.4

@export var move_speed: float = 45.0
@export var acceleration: float = 400.0
@export var knockback_strength: float = 120.0
@export var contact_damage: int = 1
@export var dark_speed_multiplier: float = 1.6
@export var light_reward: float = 15.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _eyes: AnimatedSprite2D = get_node_or_null("Eyes")
@onready var _health: Health = $Health
@onready var _hitbox: Area2D = $Hitbox

var _target: Player
var room: Room


func _ready() -> void:
	_target = get_tree().get_first_node_in_group("player")
	_health.died.connect(_on_health_died)
	_sync_eyes()
	
	
func _on_health_died() -> void:
	queue_free()
	died.emit()
	
	
func get_light_reward() -> float:
	return light_reward
	
	
func _physics_process(delta: float) -> void:
	var direction: Vector2 = _get_move_direction()
	var speed_factor: float = 1.0 if _target.get_light().is_illuminating(global_position) else dark_speed_multiplier
	
	velocity = velocity.move_toward(direction * move_speed * speed_factor, acceleration * delta)
	move_and_slide()
	
	_update_animation(direction)
	_sprite.speed_scale = speed_factor
	_update_eye_glow()
	_deal_contact_damage()
	
	
func _deal_contact_damage() -> void:
	for body: Node2D in _hitbox.get_overlapping_bodies():
		var player: Player = body as Player
		if player != null:
			player.take_damage(contact_damage, global_position.direction_to(player.global_position))
	
	
func take_damage(amount: int, hit_direction: Vector2) -> void:
	velocity = hit_direction * knockback_strength
	_flash()
	_health.take_damage(amount)
	

func _get_move_direction() -> Vector2:
	return Vector2.ZERO
	
	
func _get_chase_direction() -> Vector2:
	var to_target: Vector2 = _target.global_position - global_position
	if not test_move(global_transform, to_target):
		return to_target.normalized()
		
	var waypoint: Vector2 = room.get_next_waypoint(global_position, _target.global_position)
	return global_position.direction_to(waypoint)
	
	
func _update_animation(direction: Vector2) -> void:
	_sprite.play("idle" if direction.is_zero_approx() else "run")
	
	if direction.x != 0.0:
		_sprite.flip_h = direction.x < 0.0
		
	_sync_eyes()
	
	
func _sync_eyes():
	if _eyes == null:
		return
	
	_eyes.animation = _sprite.animation
	_eyes.frame = _sprite.frame
	_eyes.flip_h = _sprite.flip_h
	
	
func _update_eye_glow() -> void:
	if _eyes == null:
		return
	
	var strength: float = _target.get_light().get_strength(_eyes.global_position)
	_eyes.modulate.a = 1.0 - smoothstep(0.0, EYE_FADE_END, strength)
		
		
func _flash() -> void:
	_sprite.modulate = FLASH_COLOR
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, FLASH_DURATION)
