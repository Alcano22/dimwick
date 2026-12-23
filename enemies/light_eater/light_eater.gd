class_name LightEater
extends Enemy

const LIGHT_PER_HEALTH: float = 15.0
const SPRITE_BASE_Y: float = -3.0
const SPRITE_HALF_HEIGHT: float = 8.0

@export var max_eaten_light: float = 45.0
@export var max_growth: float = 0.5

@onready var _glow: PointLight2D = $PointLight2D

var _eaten_light: float = 0.0


func _ready() -> void:
	super()
	_update_size()
	
	
func absorb_light(amount: float) -> void:
	var old_bonus: int = int(_eaten_light / LIGHT_PER_HEALTH)
	_eaten_light = minf(_eaten_light + amount, max_eaten_light)
	
	var gained_health: int = int(_eaten_light / LIGHT_PER_HEALTH) - old_bonus
	if gained_health > 0:
		_health.increase(gained_health)
	_update_size()
	

func is_full() -> bool:
	return _eaten_light >= max_eaten_light
	
	
func get_light_reward() -> float:
	return light_reward + _eaten_light
	
	
func _get_move_direction() -> Vector2:
	return _get_chase_direction()
	
	
func _update_size() -> void:
	var fullness: float = _eaten_light / max_eaten_light
	var size: float = 1.0 + max_growth * fullness
	
	for sprite: AnimatedSprite2D in [_sprite, _eyes]:
		sprite.scale = Vector2.ONE * size
		sprite.position.y = SPRITE_BASE_Y - SPRITE_HALF_HEIGHT * (size - 1.0)
		
	_glow.texture_scale = lerpf(0.1, 0.35, fullness)
