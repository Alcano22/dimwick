class_name CharacterSprite
extends AnimatedSprite2D


func update_movement(direction: Vector2) -> void:
	play("idle" if direction.is_zero_approx() else "run")
	
	if direction.x != 0.0:
		flip_h = direction.x < 0.0
