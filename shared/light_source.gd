class_name LightSource
extends PointLight2D

const GROUP: StringName = &"light_sources"
const LIT_RADIUS_FACTOR: float = 0.75


func _ready() -> void:
	add_to_group(GROUP)
	
	
func is_illuminating(point: Vector2) -> bool:
	return global_position.distance_to(point) <= _get_radius(texture_scale) * LIT_RADIUS_FACTOR
	
	
func get_strength(point: Vector2) -> float:
	return clampf(1.0 - global_position.distance_to(point) / _get_radius(texture_scale), 0.0, 1.0)
	
	
func _get_radius(light_scale: float) -> float:
	return texture.get_width() / 2.0 * light_scale
