class_name Health
extends Node

signal died

@export var max_health: int = 3

var _current: int = 0


func _ready() -> void:
	_current = max_health
	
	
func take_damage(amount: int) -> void:
	if _current <= 0:
		return
		
	_current = maxi(_current - amount, 0)
	if _current == 0:
		died.emit()
