class_name Ember
extends Node2D

const TARGET_OFFSET: Vector2 = Vector2(0.0, -8.0)
const COLLECT_DISTANCE: float = 4.0
const FADE_DURATION: float = 2.0
const GLOW_COLOR: Color = Color(0.98, 0.8, 0.24, 0.25)

@export var lifetime: float = 6.0
@export var attract_radius: float = 32.0
@export var attract_acceleration: float = 500.0

var _player: Player
var _light: float = 0.0
var _speed: float = 0.0
var _is_attracted: bool = false


func launch(start: Vector2, player: Player, light: float) -> void:
	position = start
	_player = player
	_light = light
	
	
func _process(delta: float) -> void:
	if _is_attracted:
		_fly_to_player(delta)
		return
		
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
		
	scale = Vector2.ONE * minf(lifetime / FADE_DURATION, 1.0)
	_is_attracted = global_position.distance_to(_player.global_position) < attract_radius
	
	
func _fly_to_player(delta: float) -> void:
	var goal: Vector2 = _player.global_position + TARGET_OFFSET
	_speed += attract_acceleration * delta
	global_position = global_position.move_toward(goal, _speed * delta)
	
	if global_position.distance_to(goal) < COLLECT_DISTANCE:
		_player.absorb_light(_light)
		queue_free()
		
		
func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0, GLOW_COLOR)
	draw_circle(Vector2.ZERO, 2.0, Color.LIGHT_YELLOW)
