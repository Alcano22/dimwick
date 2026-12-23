class_name ShakeCamera
extends Camera2D

@export var max_shake: float = 6.0
@export var trauma_decay: float = 2.0

var _trauma: float = 0.0


func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)
	
	
func _process(delta: float) -> void:
	_trauma = maxf(_trauma - trauma_decay * delta, 0.0)
	
	var strength: float = _trauma * _trauma * max_shake
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
