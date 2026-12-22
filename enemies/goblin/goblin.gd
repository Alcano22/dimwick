class_name Goblin
extends Enemy


func _get_move_direction() -> Vector2:
	return global_position.direction_to(_target.global_position)
