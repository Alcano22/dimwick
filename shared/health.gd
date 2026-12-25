class_name Health
extends Node

signal died
signal changed(current: int, maximum: int)

@export var max_health: int = 3

var _current: int = 0
var is_invulnerable: bool = false


func _ready() -> void:
	_current = max_health
	
	
func take_damage(amount: int) -> void:
	if _current <= 0 or is_invulnerable:
		return
		
	_current = maxi(_current - amount, 0)
	changed.emit(_current, max_health)
	if _current == 0:
		died.emit()
		
		
func heal(amount: int) -> void:
	_current = mini(_current + amount, max_health)
	changed.emit(_current, max_health)
		
		
func increase(amount: int) -> void:
	max_health += amount
	_current += amount
	changed.emit(_current, max_health)
		
		
func get_current() -> int:
	return _current
