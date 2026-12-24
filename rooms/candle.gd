class_name Candle
extends StaticBody2D

const LIT_RADIUS_FACTOR: float = 0.75
const FADE_DURATION: float = 0.3

var _is_lit: bool = true
var _full_energy: float = 0.0
var _tween: Tween

@onready var _flame: AnimatedSprite2D = $AnimatedSprite2D
@onready var _light: PointLight2D = $PointLight2D
@onready var _snuff_sound: AudioStreamPlayer2D = $SnuffSound


func _ready() -> void:
	_full_energy = _light.energy
	
	
func ignite() -> void:
	_set_lit(true)
	
	
func extinguish() -> void:
	_set_lit(false)
	
	
func is_lit() -> bool:
	return _is_lit
	
	
func is_illuminating(point: Vector2) -> bool:
	var radius: float = _light.texture.get_width() / 2.0 * _light.texture_scale
	return _is_lit and global_position.distance_to(point) <= radius * LIT_RADIUS_FACTOR
	
	
func _set_lit(is_lit: bool) -> void:
	if _is_lit == is_lit:
		return
		
	_is_lit = is_lit
	_flame.play("burn" if is_lit else "fade")
	if not is_lit:
		_snuff_sound.play()
	
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_light, "energy", _full_energy if is_lit else 0.0, FADE_DURATION)
