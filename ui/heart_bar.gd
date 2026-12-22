class_name HeartBar
extends HBoxContainer

const HEALTH_PER_HEART: int = 2

@export var full_texture: Texture2D
@export var half_texture: Texture2D
@export var empty_texture: Texture2D


func set_health(current: int, maximum: int) -> void:
	var heart_count: int = ceili(float(maximum) / HEALTH_PER_HEART)
	while get_child_count() < heart_count:
		add_child(TextureRect.new())
		
	for i: int in get_child_count():
		var heart: TextureRect = get_child(i)
		heart.visible = i < heart_count
		heart.texture = _get_texture(current - i * HEALTH_PER_HEART)
		
	
func _get_texture(remaining: int) -> Texture2D:
	if remaining >= HEALTH_PER_HEART:
		return full_texture
	if remaining == 1:
		return half_texture
	return empty_texture
