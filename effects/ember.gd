class_name Ember
extends Node2D

const TARGET_OFFSET: Vector2 = Vector2(0.0, -8.0)
const COLLECT_DISTANCE: float = 4.0

@export var burn_duration: float = 4.0
@export var attract_radius: float = 32.0
@export var attract_acceleration: float = 500.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _trail: CPUParticles2D = $Trail

var _player: Player
var _light: float = 0.0
var _speed: float = 0.0
var _is_attracted: bool = false


func _ready() -> void:
	_sprite.animation_finished.connect(queue_free)
	
	
func launch(start: Vector2, player: Player, light: float) -> void:
	position = start
	_player = player
	_light = light
	
	
func _process(delta: float) -> void:
	if _is_attracted:
		_fly_to_player(delta)
		return
		
	burn_duration -= delta
	if burn_duration <= 0.0:
		_sprite.play("fade")
		
	if global_position.distance_to(_player.global_position) < attract_radius:
		_start_flying()
		
		
func _start_flying() -> void:
	_is_attracted = true
	_sprite.play("fly")
	_trail.emitting = true
	
	
func _fly_to_player(delta: float) -> void:
	var goal: Vector2 = _player.global_position + TARGET_OFFSET
	_speed += attract_acceleration * delta
	global_position = global_position.move_toward(goal, _speed * delta)
	
	if global_position.distance_to(goal) < COLLECT_DISTANCE:
		_player.absorb_light(_light)
		queue_free()
