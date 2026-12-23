class_name Goblin
extends Enemy


func _get_move_direction() -> Vector2:
	return _get_chase_direction()
