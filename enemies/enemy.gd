class_name Enemy
extends CharacterBody2D

signal died

const FLASH_COLOR: Color = Color(4.0, 4.0, 4.0)
const FLASH_DURATION: float = 0.15
const EYE_FADE_END: float = 0.4
const GROUP: StringName = &"enemies"

@export var move_speed: float = 45.0
@export var acceleration: float = 400.0
@export var knockback_strength: float = 120.0
@export var contact_damage: int = 1
@export var dark_speed_multiplier: float = 1.6
@export var light_reward: float = 15.0

@onready var _sprite: CharacterSprite = $AnimatedSprite2D
@onready var _eyes: AnimatedSprite2D = get_node_or_null("Eyes")
@onready var _health: Health = $Health
@onready var _hitbox: Area2D = $Hitbox

var _target: Player
var room: Room


func _ready() -> void:
	add_to_group(GROUP)
	_target = get_tree().get_first_node_in_group("player")
	_health.died.connect(_on_health_died)
	_sync_eyes()
	
	
func _on_health_died() -> void:
	queue_free()
	died.emit()
	
	
func get_light_reward() -> float:
	return light_reward
	
	
func get_health() -> Health:
	return _health
	
	
func is_weakened_by_light() -> bool:
	return dark_speed_multiplier > 1.0
	
	
func get_height() -> float:
	var frame: Texture2D = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	return frame.get_height() / 2.0 * _sprite.scale.y - _sprite.position.y
	
	
func _physics_process(delta: float) -> void:
	var direction: Vector2 = _get_move_direction()
	var speed_factor: float = 1.0 if _is_in_light() else dark_speed_multiplier
	
	velocity = velocity.move_toward(direction * move_speed * speed_factor, acceleration * delta)
	move_and_slide()
	
	_sprite.update_movement(direction)
	_sync_eyes()
	_sprite.speed_scale = speed_factor
	_update_eye_glow()
	_deal_contact_damage()
	
	
func _is_in_light() -> bool:
	for light: LightSource in get_tree().get_nodes_in_group(LightSource.GROUP):
		if light.is_illuminating(global_position):
			return true
	return room.is_lit_by_candle(global_position)
	
	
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
	return _get_chase_direction()
	
	
func _get_chase_direction() -> Vector2:
	var to_target: Vector2 = _target.global_position - global_position
	if not test_move(global_transform, to_target):
		return to_target.normalized()
		
	var waypoint: Vector2 = room.get_next_waypoint(global_position, _target.global_position)
	return global_position.direction_to(waypoint)
	
	
func _sync_eyes() -> void:
	if _eyes == null:
		return
	
	_eyes.animation = _sprite.animation
	_eyes.frame = _sprite.frame
	_eyes.flip_h = _sprite.flip_h
	_eyes.scale = _sprite.scale
	
	
func _update_eye_glow() -> void:
	if _eyes == null:
		return
	
	var strength: float = 0.0
	for light: LightSource in get_tree().get_nodes_in_group(LightSource.GROUP):
		strength = maxf(strength, light.get_strength(_eyes.global_position))
	_eyes.modulate.a = 1.0 - smoothstep(0.0, EYE_FADE_END, strength)
		
		
func _flash() -> void:
	_sprite.modulate = FLASH_COLOR
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, FLASH_DURATION)
