class_name PlayerLight
extends PointLight2D

const LIT_RADIUS_FACTOR: float = 0.75
const LOW_LIGHT_RATIO: float = 0.35
const FLICKER_STRENGTH: float = 0.04

@export var min_scale: float = 0.18
@export var max_scale: float = 0.6
@export var smoothing: float = 10.0

var _base_scale: float = 0.0
var _kick: float = 0.0


func update_light(ratio: float, delta: float) -> void:
	var weight: float = 1.0 - exp(-smoothing * delta)
	_base_scale = lerpf(_base_scale, lerpf(min_scale, max_scale, ratio), weight)
	_kick = lerpf(_kick, 0.0, weight)
	
	texture_scale = maxf(_base_scale + _kick + _get_flicker(ratio), 0.05)
	

func kick(amount: float) -> void:
	_kick += amount
	
	
func is_illuminating(point: Vector2) -> bool:
	return global_position.distance_to(point) <= _get_radius(_base_scale) * LIT_RADIUS_FACTOR
	
	
func get_strength(point: Vector2) -> float:
	return clampf(1.0 - global_position.distance_to(point) / _get_radius(texture_scale), 0.0, 1.0)
	
	
func _get_radius(light_scale: float) -> float:
	return texture.get_width() / 2.0 * light_scale
	
	
func _get_flicker(ratio: float) -> float:
	var time: float = Time.get_ticks_msec() / 1000.0
	var strength: float = clampf(1.0 - ratio / LOW_LIGHT_RATIO, 0.0, 1.0)
	return sin(time * 23.0) * sin(time * 37.0) * FLICKER_STRENGTH * strength
